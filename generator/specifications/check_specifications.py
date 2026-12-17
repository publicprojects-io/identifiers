#!/usr/bin/env python3
"""Check generated specification packages.

For each package directory given:
  (a) the Markdown: YAML front matter (title, identifier, version, status) on every document,
      internal links and anchors resolve, tables are well formed, no TODO; the algorithm
      fragment of its def passes the lint of spec_defs.py; test-vectors.json agrees with
      spec/test-vectors.md;
  (b) every vector against the Rust crates, through a throwaway runner in target/spec-check
      that depends on the crates by path (difftest_langs.run_rust);
  (c) prints `packages failing: X of N`.

Usage: python3 -I generator/specifications/check_specifications.py specifications/*/
       python3 -I generator/specifications/check_specifications.py --algorithms [def-name ...]
"""

import json
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE))
import spec_defs as sd  # noqa: E402
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

FRONT_KEYS = ("title", "identifier", "version", "status")


# ---------------------------------------------------------------------------------------------
# Markdown.

def strip_code(text):
    """The text with fenced blocks blanked (line count kept) and inline code spans removed."""
    out, fence = [], False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            fence = not fence
            out.append("")
        elif fence:
            out.append("")
        else:
            out.append(re.sub(r"`[^`]*`", "``", line))
    return out, fence


def slug(heading):
    h = heading.strip().lower()
    h = re.sub(r"<[^>]+>", "", h)
    h = h.replace("`", "")
    h = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", h)
    h = "".join(ch for ch in h if ch.isalnum() or ch in " -_")
    return h.replace(" ", "-")


def anchors(path, cache={}):
    if path not in cache:
        text = path.read_text(encoding="utf-8")
        found, counts = set(), {}
        lines, _ = strip_code(text)
        raw = text.split("\n")
        for i, line in enumerate(lines):
            m = re.match(r"^(#{1,6}) (.+)$", raw[i]) if line else None
            if m:
                s = slug(m.group(2))
                n = counts.get(s, 0)
                found.add(s if n == 0 else f"{s}-{n}")
                counts[s] = n + 1
        found |= set(re.findall(r'<a id="([^"]+)"></a>', text))
        cache[path] = found
    return cache[path]


def check_front(path, text, slug_, problems):
    if not text.startswith("---\n"):
        problems.append(f"{path.name}: no YAML front matter")
        return
    end = text.find("\n---\n", 4)
    if end < 0:
        problems.append(f"{path.name}: unterminated front matter")
        return
    keys = {}
    for line in text[4:end].split("\n"):
        k, _, v = line.partition(":")
        keys[k.strip()] = v.strip()
    for k in FRONT_KEYS:
        if not keys.get(k):
            problems.append(f"{path.name}: front matter lacks {k}")
    if keys.get("identifier") != slug_:
        problems.append(f"{path.name}: front matter identifier {keys.get('identifier')!r} is not {slug_!r}")
    if keys.get("version") != rs.VERSION:
        problems.append(f"{path.name}: front matter version {keys.get('version')!r} is not {rs.VERSION}")


def cells(row):
    return len(re.split(r"(?<!\\)\|", row.strip())) - 2


def check_markdown(path, pkg, slug_, problems):
    text = path.read_text(encoding="utf-8")
    name = str(path.relative_to(pkg))
    check_front(path.relative_to(pkg), text, slug_, problems)
    if "TODO" in text or "TBD" in text:
        problems.append(f"{name}: contains TODO/TBD")
    lines, open_fence = strip_code(text)
    if open_fence:
        problems.append(f"{name}: unterminated code fence")
    raw = text.split("\n")
    # Links.
    for i, line in enumerate(lines):
        for target in re.findall(r"\]\(([^)\s]+)\)", line):
            if re.match(r"^[a-z]+:", target):
                if not target.startswith(("https://", "http://", "mailto:")):
                    problems.append(f"{name}:{i + 1}: odd link {target}")
                continue
            file_part, _, frag = target.partition("#")
            dest = (path.parent / file_part).resolve() if file_part else path
            if not dest.exists():
                problems.append(f"{name}:{i + 1}: broken link {target}")
            elif frag and (dest.suffix != ".md" or frag not in anchors(dest)):
                problems.append(f"{name}:{i + 1}: missing anchor {target}")
    # Tables: a header row, a separator row, and the same number of cells in every row.
    i = 0
    while i < len(raw):
        if lines[i].startswith("|"):
            start = i
            while i < len(raw) and lines[i].startswith("|"):
                i += 1
            block = raw[start:i]
            width = cells(block[0])
            if len(block) < 2 or not re.fullmatch(r"\|(\s*:?-{3,}:?\s*\|)+", block[1].strip()):
                problems.append(f"{name}:{start + 1}: table without a separator row")
            for j, row in enumerate(block):
                if not row.rstrip().endswith("|"):
                    problems.append(f"{name}:{start + j + 1}: table row does not end with |")
                if cells(row) != width:
                    problems.append(f"{name}:{start + j + 1}: table row has {cells(row)} cells, header has {width}")
        else:
            i += 1


def check_vectors_json(pkg, c_slug, crate, problems):
    try:
        data = json.loads((pkg / "test-vectors.json").read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        problems.append(f"test-vectors.json: {e}")
        return None
    if data.get("identifier") != c_slug or data.get("crate") != crate or data.get("version") != rs.VERSION:
        problems.append("test-vectors.json: identifier, crate or version mismatch")
    if data.get("kinds") != {k: t for k, _, t in rs.ERRORS}:
        problems.append("test-vectors.json: kinds differ from the fixed descriptions")
    md = (pkg / "spec" / "test-vectors.md").read_text(encoding="utf-8")
    for v in data.get("vectors", []):
        if v.get("expected") not in ["Ok"] + lc.KINDS:
            problems.append(f"test-vectors.json: {v.get('id')}: bad expected {v.get('expected')!r}")
        row = f'| <a id="{v["id"].lower()}"></a>{v["id"]} | {rs.code_cell(v["input"])} | `{v["expected"]}` | {rs.code_cell(v["compact"])} |'
        if row not in md:
            problems.append(f"test-vectors.json: {v['id']} is not the same row in spec/test-vectors.md")
    for v in data.get("compact_vectors", []):
        row = f'| <a id="{v["id"].lower()}"></a>{v["id"]} | {rs.code_cell(v["input"])} | {rs.code_cell(v["compact"])} |'
        if row not in md:
            problems.append(f"test-vectors.json: {v['id']} is not the same row in spec/test-vectors.md")
    if len(data.get("vectors", [])) != md.count('<a id="tv-'):
        problems.append("test-vectors.json and spec/test-vectors.md have different numbers of worked examples")
    if not data.get("vectors"):
        problems.append("test-vectors.json: no vectors")
    return data


# ---------------------------------------------------------------------------------------------
# Rust.

def unescape(s):
    return re.sub(r"\\u\{([0-9a-f]+)\}", lambda m: chr(int(m.group(1), 16)), s)


def rust_results(cases, crates):
    """{(crate, input): (result, compact)} from the Rust crates."""
    import difftest_langs as dl
    dl.WORK = rs.ROOT / "target" / "spec-check"
    binary = dl.run_rust(cases, crates)
    unique = list(dict.fromkeys(cases))
    stdin = "".join(f"{k}\t{dl.escape(v)}\n" for k, v in unique)
    out = subprocess.run([str(binary)], input=stdin, capture_output=True, text=True, check=True).stdout
    lines = out.split("\n")[:-1]
    if len(lines) != len(unique):
        sys.exit(f"Rust runner returned {len(lines)} lines for {len(unique)} inputs")
    results = {}
    for (k, v), line in zip(unique, lines):
        result, _, compact = line.partition("\t")
        results[(k, v)] = (result, unescape(compact))
    return results


# ---------------------------------------------------------------------------------------------

def main(args):
    if args[:1] == ["--algorithms"]:
        problems = sd.lint_all(args[1:])
        print("\n".join(problems)) if problems else None
        print(f"algorithm problems: {len(problems)}")
        return 1 if problems else 0
    by_crate = {rs.NAME_OVERRIDES.get(s, s): s for s in rs.load_metadata()}
    def_names = lc.ts.rust_def_names()
    sections = sd.def_sections()
    pkgs = [Path(a).resolve() for a in args] or [lc.package_dir(c, "specifications") for c in by_crate]
    problems, data = {}, {}
    for pkg in pkgs:
        p = problems.setdefault(pkg, [])
        ident = pkg.parent / "identifier.toml"
        crate = rs.tomllib.loads(ident.read_text(encoding="utf-8"))["crate"] if ident.is_file() else ""
        slug_ = by_crate.get(crate)
        if pkg.name != "specifications" or slug_ is None:
            p.append("not a specification package of a known identifier")
            continue
        for need in ["README.md", "LICENSE.md", "LICENSES", ".gitignore", "test-vectors.json"] + [f"spec/{d}" for d, _, _ in __import__("generate_specifications").DOCS]:
            if not (pkg / need).exists():
                p.append(f"missing {need}")
        for md in sorted(pkg.rglob("*.md")):
            rel = md.relative_to(pkg)
            if rel.parts[0] in ("LICENSES",) or rel.name == "LICENSE.md":
                continue
            check_markdown(md, pkg, slug_, p)
        name = def_names[slug_]
        p += sd.lint_fragment(name, sections[name])
        algo = (pkg / "spec" / "algorithm.md")
        if algo.exists() and "has not been written yet" in algo.read_text(encoding="utf-8"):
            p.append("spec/algorithm.md: generated without an algorithm fragment (regenerate)")
        d = check_vectors_json(pkg, slug_, crate, p)
        if d:
            data[pkg] = (crate, d)
    # Rust verification of every vector, in one runner build.
    cases = []
    for pkg, (crate, d) in data.items():
        cases += [(crate, v["input"]) for v in d.get("vectors", []) + d.get("compact_vectors", [])]
    if cases:
        results = rust_results(cases, sorted({k for k, _ in cases}))
        checked = 0
        for pkg, (crate, d) in data.items():
            for v in d.get("vectors", []):
                got = results[(crate, v["input"])]
                checked += 1
                if got[0] != v["expected"]:
                    problems[pkg].append(f"{v['id']} {v['input']!r}: expected {v['expected']}, Rust gives {got[0]}")
                if got[1] != v["compact"]:
                    problems[pkg].append(f"{v['id']} {v['input']!r}: compact {v['compact']!r}, Rust gives {got[1]!r}")
            for v in d.get("compact_vectors", []):
                got = results[(crate, v["input"])]
                checked += 1
                if got[1] != v["compact"]:
                    problems[pkg].append(f"{v['id']} {v['input']!r}: compact {v['compact']!r}, Rust gives {got[1]!r}")
        print(f"verified {checked} vectors against the Rust crates")
    failing = 0
    for pkg in pkgs:
        if problems[pkg]:
            failing += 1
            print(f"FAIL {pkg.name}")
            for line in problems[pkg][:25]:
                print(f"  {line}")
            if len(problems[pkg]) > 25:
                print(f"  ... and {len(problems[pkg]) - 25} more")
    print(f"packages failing: {failing} of {len(pkgs)}")
    return 1 if failing else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
