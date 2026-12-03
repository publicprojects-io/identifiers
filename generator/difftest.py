#!/usr/bin/env python3
"""Differential test: every Rust crate and its TypeScript twin must agree on every input.

For each identifier, inputs are derived from its worked examples: every single-character
substitution (digits, letters, lower case, separators, non-ASCII), deletion and insertion, a
two-byte character in place of two characters, random strings over the identifier's alphabet at
nearby lengths, and a few fixed edge cases. Rust results come from a throwaway binary that
depends on every crate by path (test tooling only; the crates themselves share nothing). TypeScript
results come from Node, which runs each package's src/index.ts directly.

Usage: python3 -I generator/difftest.py [identifier ...]
"""

import json
import random
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import generate as rs  # noqa: E402

ROOT = rs.ROOT
WORK = ROOT / "target" / "difftest"
SUBS = (
    list("0123456789")
    + list("AKOXZ")
    + list("az")
    + list(" -./+()§éßÑ€\u0000")
    + ["\t", "\n", "\r", "\x0b", "\x0c", "\x1c", "\x7f", "\u0085", "\u00a0", "\u2028", "\u3000", "\ufeff", "𝟘"]
)


def inputs_for(examples, rng, slug=""):
    out = set()
    for ex, _ in examples:
        chars = list(ex)
        out.add(ex)
        for i in range(len(chars)):
            for s in SUBS:
                out.add("".join(chars[:i] + [s] + chars[i + 1:]))
            out.add("".join(chars[:i] + chars[i + 1:]))
            for s in "0A-":
                out.add("".join(chars[:i] + [s] + chars[i:]))
            if i + 1 < len(chars):
                for s in "éÑ":
                    out.add("".join(chars[:i] + [s] + chars[i + 2:]))
                out.add("".join(chars[:i] + [chars[i + 1], chars[i]] + chars[i + 2:]))
        alphabet = sorted(set(rs.compact_py(slug, ex))) or ["0"]
        n = len(ex)
        for length in range(max(0, n - 3), n + 4):
            for _ in range(60):
                out.add("".join(rng.choice(alphabet + list("0123456789")) for _ in range(length)))
        compact = rs.compact_py(slug, ex)
        for _ in range(300):
            out.add(compact[:-1] + rng.choice("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"))
            out.add("".join(c if not c.isdigit() else rng.choice("0123456789") for c in compact))
    out |= {"", " ", "-", "§", "é" * 6, "0" * 20, "9" * 13, "A" * 9}
    return sorted(out)


def main():
    info = rs.load_metadata()
    defs = rs.load_defs()
    vectors = json.loads((rs.HERE / "vectors.json").read_text(encoding="utf-8"))
    status = rs.load_status()
    helpers, order = rs.load_helpers()
    only = set(sys.argv[1:])
    rng = random.Random(20261130)
    cases = []
    crates = []
    for slug in sorted(info):
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        if only and slug not in only and crate not in only:
            continue
        pkg = ROOT / crate / f"{crate}-typescript" / "src" / "index.ts"
        if not pkg.exists():
            continue
        ts = status.get(slug, [slug, "", ""])[2]
        vec = vectors.get(ts, []) if ts.startswith("validate") else []
        c = rs.Ctx(slug, crate, defs[slug], dict(info[slug], slug=slug), None, vec, helpers, order)
        crates.append(crate)
        for value in inputs_for(c.examples, rng, c.slug):
            cases.append({"crate": crate, "input": value})

    WORK.mkdir(parents=True, exist_ok=True)
    (WORK / "src").mkdir(exist_ok=True)
    deps = "\n".join(f'{c.replace("-", "_")} = {{ package = "{c}", path = "../../{c}/{c}-rust" }}' for c in crates)
    (WORK / "Cargo.toml").write_text(f'''[package]
name = "difftest"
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
    (WORK / "src" / "main.rs").write_text(f'''//! Reads "crate\\tinput-as-JSON-string" lines; writes "result\\tcompact-as-JSON" lines.
use std::io::{{BufRead, Write}};

fn main() {{
    let stdin = std::io::stdin();
    let mut out = std::io::BufWriter::new(std::io::stdout());
    for line in stdin.lock().lines() {{
        let line = line.unwrap();
        let (krate, json) = line.split_once('\\t').unwrap();
        let input: String = parse_json_string(json);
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

fn parse_json_string(s: &str) -> String {{
    // Inputs are written by difftest.py as JSON strings with every non-ASCII-alphanumeric
    // character escaped as \\u{{hex}}.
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

    def escape(s):
        return "".join(ch if ch.isascii() and ch.isalnum() else "\\u{%x}" % ord(ch) for ch in s)

    lines = "".join(f"{case['crate']}\t{escape(case['input'])}\n" for case in cases)
    subprocess.run(["cargo", "build", "--release", "-q"], cwd=WORK, check=True)
    rust = subprocess.run([str(WORK / "target" / "release" / "difftest")], input=lines.encode(),
                          capture_output=True, check=True).stdout.decode().splitlines()

    (WORK / "cases.json").write_text(json.dumps(cases, ensure_ascii=False), encoding="utf-8")
    (WORK / "run.mjs").write_text('''import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
const [casesPath, root] = process.argv.slice(2);
const cases = JSON.parse(readFileSync(casesPath, "utf8"));
const modules = new Map();
const escape = (s) => [...s].map((c) => /^[A-Za-z0-9]$/.test(c) ? c : `\\\\u{${c.codePointAt(0).toString(16)}}`).join("");
const out = [];
for (const { crate, input } of cases) {
    if (!modules.has(crate)) {
        modules.set(crate, await import(pathToFileURL(`${root}/${crate}/${crate}-typescript/src/index.ts`).href));
    }
    const m = modules.get(crate);
    let result;
    try {
        const r = m.validate(input);
        result = r.valid ? "Ok" : r.error;
    } catch (e) {
        result = `THREW ${e}`;
    }
    let compact;
    try { compact = escape(m.compact(input)); } catch (e) { compact = `THREW ${e}`; }
    out.push(`${result}\\t${compact}`);
}
process.stdout.write(out.join("\\n") + "\\n");
''', encoding="utf-8")
    ts = subprocess.run(["node", "--no-warnings", str(WORK / "run.mjs"), str(WORK / "cases.json"), str(ROOT)],
                        capture_output=True, check=True).stdout.decode().splitlines()

    mismatches = {}
    for case, r, t in zip(cases, rust, ts, strict=True):
        if r != t:
            mismatches.setdefault(case["crate"], []).append((case["input"], r, t))
    print(f"{len(cases)} inputs across {len(crates)} identifiers")
    counts = {}
    for r in rust:
        kind = r.split("\t", 1)[0]
        counts[kind] = counts.get(kind, 0) + 1
    print("results: " + ", ".join(f"{k} {v}" for k, v in sorted(counts.items())))
    for crate, rows in sorted(mismatches.items()):
        print(f"MISMATCH {crate}: {len(rows)}")
        for value, r, t in rows[:5]:
            print(f"    {json.dumps(value, ensure_ascii=False)}  rust={r}  ts={t}")
    if mismatches:
        sys.exit(1)
    print("all identical")


if __name__ == "__main__":
    main()
