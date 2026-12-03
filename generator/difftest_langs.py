#!/usr/bin/env python3
"""Differential test: every Rust crate and its sibling language twins must agree on every input.

The inputs are exactly those of difftest.py (the Rust-versus-TypeScript test): derived from each
identifier's worked examples by substitution, deletion, insertion, multi-byte replacement and
random strings. For each input the Rust crate's `validate` and `compact` results are compared
with each other language's. The runners are throwaway programs that depend on every package by
path (test tooling only; the packages themselves share nothing).

Usage: python3 -I generator/difftest_langs.py [--lang csharp,java,go,...] [--work NAME] [identifier ...]
An identifier is a slug, a crate name, or a def name (such as nhs-number, which covers every slug
that shares it). --work keeps concurrent runs apart (default: "default").
"""

import json
import os
import random
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import difftest as dt  # noqa: E402
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

ROOT = rs.ROOT
WORK = ROOT / "target" / "difftest-langs"  # replaced by --work NAME (one per concurrent run)


def escape(s):
    return "".join(ch if ch.isascii() and ch.isalnum() else "\\u{%x}" % ord(ch) for ch in s)


def cases_for(only):
    info = rs.load_metadata()
    defs = rs.load_defs()
    vectors = json.loads((rs.HERE / "vectors.json").read_text(encoding="utf-8"))
    status = rs.load_status()
    helpers, order = rs.load_helpers()
    rng = random.Random(20261130)
    def_names = lc.ts.rust_def_names()
    cases, crates = [], []
    for slug in sorted(info):
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        if only and slug not in only and crate not in only and def_names[slug] not in only:
            continue
        tsv = status.get(slug, [slug, "", ""])[2]
        vec = vectors.get(tsv, []) if tsv.startswith("validate") else []
        c = rs.Ctx(slug, crate, defs[slug], dict(info[slug], slug=slug), None, vec, helpers, order)
        crates.append(crate)
        for value in dt.inputs_for(c.examples, rng, c.slug):
            cases.append((crate, value))
    return cases, crates


def run_rust(cases, crates):
    work = WORK / "rust"
    (work / "src").mkdir(parents=True, exist_ok=True)
    deps = "\n".join(f'{c.replace("-", "_")} = {{ package = "{c}", path = "{lc.package_dir(c, "rust", ROOT)}" }}' for c in crates)
    (work / "Cargo.toml").write_text(f'''[package]
name = "difftest-langs"
version = "0.0.0"
edition = "2024"
publish = false

[workspace]

[dependencies]
{deps}
''', encoding="utf-8")
    arms = "\n".join(
        f'            "{c}" => ({c.replace("-", "_")}::validate(&input).err().map(|e| format!("{{e:?}}")), {c.replace("-", "_")}::compact(&input)),'
        for c in crates)
    (work / "src" / "main.rs").write_text(f'''use std::io::{{BufRead, Write}};

fn main() {{
    let stdin = std::io::stdin();
    let mut out = std::io::BufWriter::new(std::io::stdout());
    for line in stdin.lock().lines() {{
        let line = line.unwrap();
        let (krate, json) = line.split_once('\\t').unwrap();
        let input = unescape(json);
        let (result, compact) = match krate {{
{arms}
            _ => panic!("unknown crate {{krate}}"),
        }};
        writeln!(out, "{{}}\\t{{}}", result.unwrap_or_else(|| "Ok".into()), escape(&compact)).unwrap();
    }}
}}

fn escape(s: &str) -> String {{
    s.chars().map(|c| if c.is_ascii_alphanumeric() {{ c.to_string() }} else {{ format!("\\\\u{{{{{{:x}}}}}}", c as u32) }}).collect()
}}

fn unescape(s: &str) -> String {{
    let mut out = String::new();
    let mut rest = s;
    while let Some(i) = rest.find("\\\\u{{") {{
        out.push_str(&rest[..i]);
        let end = rest[i..].find('}}').unwrap() + i;
        out.push(char::from_u32(u32::from_str_radix(&rest[i + 3..end], 16).unwrap()).unwrap());
        rest = &rest[end + 1..];
    }}
    out.push_str(rest);
    out
}}
''', encoding="utf-8")
    subprocess.run(["cargo", "build", "--release", "-q"], cwd=work, check=True)
    return work / "target" / "release" / "difftest-langs"


# ---------------------------------------------------------------------------------------------
# C#

CS_MAIN = r'''using System;
using System.IO;
using System.Text;

static class Program
{
    static string Escape(string s)
    {
        var sb = new StringBuilder();
        foreach (var r in s.EnumerateRunes())
        {
            if (r.IsAscii && char.IsAsciiLetterOrDigit((char)r.Value))
            {
                sb.Append((char)r.Value);
            }
            else
            {
                sb.Append("\\u{").Append(r.Value.ToString("x")).Append('}');
            }
        }
        return sb.ToString();
    }

    static string Unescape(string s)
    {
        var sb = new StringBuilder();
        var i = 0;
        while (i < s.Length)
        {
            if (s[i] == '\\' && i + 2 < s.Length && s[i + 1] == 'u' && s[i + 2] == '{')
            {
                var end = s.IndexOf('}', i);
                sb.Append(char.ConvertFromUtf32(Convert.ToInt32(s.Substring(i + 3, end - i - 3), 16)));
                i = end + 1;
            }
            else
            {
                sb.Append(s[i]);
                i++;
            }
        }
        return sb.ToString();
    }

    static void Main()
    {
        var stdout = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false));
        string? line;
        while ((line = Console.ReadLine()) != null)
        {
            var tab = line.IndexOf('\t');
            var krate = line[..tab];
            var input = Unescape(line[(tab + 1)..]);
            string result, compact;
            try
            {
                (result, compact) = Run(krate, input);
            }
            catch (Exception e)
            {
                (result, compact) = ("THREW " + e.GetType().Name, "");
            }
            stdout.Write(result);
            stdout.Write('\t');
            stdout.Write(Escape(compact));
            stdout.Write('\n');
        }
        stdout.Flush();
    }

    static (string, string) Run(string krate, string input) => krate switch
    {
__ARMS__
        _ => throw new InvalidOperationException(krate),
    };
}
'''


def run_csharp(crates):
    work = WORK / "csharp"
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if lc.package_dir(c, "csharp", ROOT).exists()]
    ver = subprocess.check_output(["dotnet", "--version"], text=True).strip()
    major = ver.split(".", 1)[0]
    if not major.isdigit():
        major = "8"
    compiles = "\n".join(
        f'    <Compile Include="{lc.package_dir(c, "csharp", ROOT)}/src/PublicProjects.{rs.pascal(c)}/{rs.pascal(c)}.cs" Link="identifiers/{c}.cs" />'
        for c in present)
    (work / "Runner.csproj").write_text(f'''<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net{major}.0</TargetFramework>
    <RollForward>Major</RollForward>
    <Nullable>enable</Nullable>
    <ImplicitUsings>disable</ImplicitUsings>
    <UseSharedCompilation>false</UseSharedCompilation>
  </PropertyGroup>
  <ItemGroup>
{compiles}
  </ItemGroup>
</Project>
''', encoding="utf-8")
    arms = "\n".join(
        f'        "{c}" => (PublicProjects.{rs.pascal(c)}.Validate(input)?.ToString() ?? "Ok", PublicProjects.{rs.pascal(c)}.Compact(input)),'
        for c in present)
    (work / "Program.cs").write_text(CS_MAIN.replace("__ARMS__", arms), encoding="utf-8")
    cli_home = work / "dotnet-home"
    cli_home.mkdir(exist_ok=True)
    env = dict(
        os.environ,
        DOTNET_CLI_HOME=str(cli_home),
        DOTNET_NOLOGO="1",
        DOTNET_CLI_TELEMETRY_OPTOUT="1",
        MSBUILDDISABLENODEREUSE="1",
    )
    subprocess.run(
        ["dotnet", "build", str(work / "Runner.csproj"), "-m:1", "-c", "Release", "-v", "q", "-nologo", "-o", str(work / "out")],
        cwd=work, env=env, check=True, stdout=subprocess.DEVNULL,
    )
    return present, ["dotnet", str(work / "out" / "Runner.dll")]


# ---------------------------------------------------------------------------------------------
# Java

JAVA_MAIN = r'''import java.io.*;
import java.nio.charset.StandardCharsets;

public final class Runner {
    static String escape(String s) {
        StringBuilder sb = new StringBuilder();
        s.codePoints().forEach(cp -> {
            if (cp < 128 && Character.isLetterOrDigit(cp)) {
                sb.append((char) cp);
            } else {
                sb.append("\\u{").append(Integer.toHexString(cp)).append('}');
            }
        });
        return sb.toString();
    }

    static String unescape(String s) {
        StringBuilder sb = new StringBuilder();
        int i = 0;
        while (i < s.length()) {
            if (s.startsWith("\\u{", i)) {
                int end = s.indexOf('}', i);
                sb.appendCodePoint(Integer.parseInt(s.substring(i + 3, end), 16));
                i = end + 1;
            } else {
                sb.append(s.charAt(i));
                i++;
            }
        }
        return sb.toString();
    }

    public static void main(String[] args) throws IOException {
        BufferedReader in = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
        PrintWriter out = new PrintWriter(new BufferedWriter(new OutputStreamWriter(System.out, StandardCharsets.UTF_8)));
        String line;
        while ((line = in.readLine()) != null) {
            int tab = line.indexOf('\t');
            String krate = line.substring(0, tab);
            String input = unescape(line.substring(tab + 1));
            String result;
            String compact;
            try {
                String[] r = run(krate, input);
                result = r[0];
                compact = r[1];
            } catch (RuntimeException e) {
                result = "THREW " + e.getClass().getSimpleName();
                compact = "";
            }
            out.print(result);
            out.print('\t');
            out.print(escape(compact));
            out.print('\n');
        }
        out.flush();
    }

    static String kind(Enum<?> k) {
        String n = k.name();
        return n.charAt(0) + n.substring(1).toLowerCase(java.util.Locale.ROOT);
    }

    static String[] run(String krate, String input) {
        switch (krate) {
__ARMS__
            default:
                throw new IllegalStateException(krate);
        }
    }
}
'''


def run_java(crates):
    work = WORK / "java"
    (work / "classes").mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if lc.package_dir(c, "java", ROOT).exists()]
    arms = []
    for c in present:
        q = f"io.publicprojects.{c.replace('-', '_')}.{rs.pascal(c)}"
        arms.append(f'            case "{c}":\n                return new String[] {{{q}.validate(input).map(Runner::kind).orElse("Ok"), {q}.compact(input)}};')
    (work / "Runner.java").write_text(JAVA_MAIN.replace("__ARMS__", "\n".join(arms)), encoding="utf-8")
    sources = [str(work / "Runner.java")]
    for c in present:
        for p in (lc.package_dir(c, "java", ROOT) / "src" / "main" / "java").rglob("*.java"):
            if p.name != "module-info.java":
                sources.append(str(p))
    (work / "sources.txt").write_text("\n".join(sources), encoding="utf-8")
    java_home = os.environ.get("JAVA_HOME", "")
    sdkman = os.path.expanduser("~/.sdkman/candidates/java/current")
    if os.access(os.path.join(java_home, "bin", "javac"), os.X_OK):
        javac, java = os.path.join(java_home, "bin", "javac"), os.path.join(java_home, "bin", "java")
    elif os.access(os.path.join(sdkman, "bin", "javac"), os.X_OK):
        javac, java = os.path.join(sdkman, "bin", "javac"), os.path.join(sdkman, "bin", "java")
    else:
        javac, java = "javac", "java"
    subprocess.run([javac, "-encoding", "UTF-8", "-nowarn", "-d", str(work / "classes"), "@" + str(work / "sources.txt")],
                   check=True)
    return present, [java, "-cp", str(work / "classes"), "Runner"]


# ---------------------------------------------------------------------------------------------
# Go

GO_MAIN = r'''package main

import (
	"bufio"
	"errors"
	"fmt"
	"os"
	"strconv"
	"strings"
	"unicode/utf8"

__IMPORTS__
)

func escape(s string) string {
	var b strings.Builder
	for len(s) > 0 {
		r, size := utf8.DecodeRuneInString(s)
		if r < 128 && ((r >= '0' && r <= '9') || (r >= 'a' && r <= 'z') || (r >= 'A' && r <= 'Z')) {
			b.WriteRune(r)
		} else {
			fmt.Fprintf(&b, "\\u{%x}", r)
		}
		s = s[size:]
	}
	return b.String()
}

func unescape(s string) string {
	var b strings.Builder
	for {
		i := strings.Index(s, "\\u{")
		if i < 0 {
			b.WriteString(s)
			return b.String()
		}
		b.WriteString(s[:i])
		end := strings.IndexByte(s[i:], '}') + i
		n, _ := strconv.ParseInt(s[i+3:end], 16, 32)
		b.WriteRune(rune(n))
		s = s[end+1:]
	}
}

type kinded interface{ String() string }

func kind(err error) string {
	if err == nil {
		return "Ok"
	}
	var k kinded
	if errors.As(err, &k) {
		return k.String()
	}
	return "UNKNOWN " + err.Error()
}

func run(krate, input string) (string, string) {
	switch krate {
__ARMS__
	}
	panic(krate)
}

func main() {
	in := bufio.NewScanner(os.Stdin)
	in.Buffer(make([]byte, 1<<20), 1<<20)
	out := bufio.NewWriter(os.Stdout)
	for in.Scan() {
		line := in.Text()
		tab := strings.IndexByte(line, '\t')
		result, compact := func() (r, c string) {
			defer func() {
				if p := recover(); p != nil {
					r, c = fmt.Sprintf("THREW %v", p), ""
				}
			}()
			return run(line[:tab], unescape(line[tab+1:]))
		}()
		fmt.Fprintf(out, "%s\t%s\n", result, escape(compact))
	}
	out.Flush()
}
'''


def run_go(crates):
    work = WORK / "go"
    work.mkdir(parents=True, exist_ok=True)
    present = [c for c in crates if lc.package_dir(c, "go", ROOT).exists()]
    mods = [(c, f"github.com/publicprojects-io/{c}-with-go", c.replace("-", "_")) for c in present]
    imports = "\n".join(f'\t{lib} "{mod}"' for _, mod, lib in mods)
    arms = "\n".join(f'\tcase "{c}":\n\t\treturn kind({lib}.Validate(input)), {lib}.Compact(input)' for c, _, lib in mods)
    (work / "main.go").write_text(GO_MAIN.replace("__IMPORTS__", imports).replace("__ARMS__", arms), encoding="utf-8")
    req = "\n".join(f"\t{mod} v0.0.0" for _, mod, _ in mods)
    rep = "\n".join(f"replace {mod} => {lc.package_dir(c, 'go', ROOT)}" for c, mod, _ in mods)
    (work / "go.mod").write_text(f"module difftestlangs\n\ngo 1.22\n\nrequire (\n{req}\n)\n\n{rep}\n", encoding="utf-8")
    env = dict(os.environ, GOFLAGS="-mod=mod")
    subprocess.run(["go", "build", "-o", str(work / "runner"), "."], cwd=work, check=True, env=env)
    return present, [str(work / "runner")]


RUNNERS = {"csharp": run_csharp, "java": run_java, "go": run_go}


def plugin_runners():
    """Runners for further languages: generator/<lang>/difftest_runner.py, if present, defines
    run(crates, work, root) -> (present_crates, command). The command reads lines
    "crate<TAB>input" and writes lines "Result<TAB>compact", where Result is "Ok" or the Rust
    Error variant name, and both strings use the escaping of escape() above (every character
    other than an ASCII letter or digit written as \\u{hex} of its Unicode code point)."""
    import importlib.util
    found = {}
    for path in sorted(HERE.glob("*/difftest_runner.py")):
        lang = path.parent.name
        spec = importlib.util.spec_from_file_location(f"difftest_runner_{lang}", path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        found[lang] = (lambda m, l: lambda crates: m.run(crates, WORK / l, ROOT))(module, lang)
    return found


def main():
    global WORK
    RUNNERS.update(plugin_runners())
    args = sys.argv[1:]
    langs = list(RUNNERS)
    work = "default"
    while args and args[0] in ("--lang", "--work"):
        if args[0] == "--lang":
            langs = args[1].split(",")
        else:
            work = args[1]
        args = args[2:]
    WORK = WORK / work
    cases, crates = cases_for(set(args))
    rust_bin = run_rust(cases, crates)
    failed = False
    for lang in langs:
        (WORK / lang).mkdir(parents=True, exist_ok=True)
        present, cmd = RUNNERS[lang](crates)
        subset = [(c, v) for c, v in cases if c in set(present)]
        lines = "".join(f"{c}\t{escape(v)}\n" for c, v in subset).encode()
        rust = subprocess.run([str(rust_bin)], input=lines, capture_output=True, check=True).stdout.decode().splitlines()
        other = subprocess.run(cmd, input=lines, capture_output=True, check=True).stdout.decode().splitlines()
        mismatches = {}
        for (c, v), r, o in zip(subset, rust, other, strict=True):
            if r != o:
                mismatches.setdefault(c, []).append((v, r, o))
        print(f"{lang}: {len(subset)} inputs across {len(present)} identifiers (of {len(crates)})")
        for c, rows in sorted(mismatches.items()):
            failed = True
            print(f"  MISMATCH {c}: {len(rows)}")
            for v, r, o in rows[:5]:
                print(f"      {json.dumps(v, ensure_ascii=False)}  rust={r}  {lang}={o}")
        if not mismatches:
            print(f"  all identical")
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    main()
