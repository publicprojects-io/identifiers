#!/usr/bin/env python3
"""Generate repository navigation READMEs from the identifier metadata and Rust definitions.

Writes:
  README.md                 Repository overview, 15-language matrix, workflow, identifier index
  specifications/README.md  Overview and index of all language-neutral specifications
  <crate>/README.md         Per-identifier hub linking to all 15 language packages and the spec

Usage: python3 -I generator/generate_readmes.py
"""

import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

ROOT = rs.ROOT

# Language metadata for the root README table:
# (dir_suffix, display_name, generator_cmd, check_cmd, difftest_cmd)
LANG_META = [
    ("c", "C (C11)", "`python3 -I generator/c/generate_c.py`", "`generator/c/check.sh`", "`difftest_langs.py --lang c`"),
    ("cpp", "C++ (C++17)", "`python3 -I generator/cpp/generate_cpp.py`", "`generator/cpp/check.sh`", "`difftest_langs.py --lang cpp`"),
    ("csharp", "C# (.NET 8)", "`python3 -I generator/csharp/generate_csharp.py`", "`generator/csharp/check.sh`", "`difftest_langs.py --lang csharp`"),
    ("elixir", "Elixir", "`python3 -I generator/elixir/generate_elixir.py`", "`generator/elixir/check.sh`", "`difftest_langs.py --lang elixir`"),
    ("go", "Go", "`python3 -I generator/go/generate_go.py`", "`generator/go/check.sh`", "`difftest_langs.py --lang go`"),
    ("java", "Java", "`python3 -I generator/java/generate_java.py`", "`generator/java/check.sh`", "`difftest_langs.py --lang java`"),
    ("javascript", "JavaScript (ESM)", "`python3 -I generator/javascript/generate_javascript.py`", "`generator/javascript/check.sh`", "`difftest_langs.py --lang javascript`"),
    ("kotlin", "Kotlin", "`python3 -I generator/kotlin/generate_kotlin.py`", "`generator/kotlin/check.sh`", "`difftest_langs.py --lang kotlin`"),
    ("php", "PHP", "`python3 -I generator/php/generate_php.py`", "`generator/php/check.sh`", "`difftest_langs.py --lang php`"),
    ("python", "Python", "`python3 -I generator/python/generate_python.py`", "`generator/python/check.sh`", "`difftest_langs.py --lang python`"),
    ("ruby", "Ruby", "`python3 -I generator/ruby/generate_ruby.py`", "`generator/ruby/check.sh`", "`difftest_langs.py --lang ruby`"),
    ("rust", "Rust (reference)", "`python3 -I generator/generate.py`", "`generator/check_rust.sh`", "reference implementation"),
    ("swift", "Swift", "`python3 -I generator/swift/generate_swift.py`", "`generator/swift/check.sh`", "`difftest_langs.py --lang swift`"),
    ("typescript", "TypeScript", "`python3 -I generator/ts/generate_ts.py`", "`generator/ts/check.sh`", "`difftest.py`"),
    ("zig", "Zig", "`python3 -I generator/zig/generate_zig.py`", "`generator/zig/check.sh`", "`difftest_langs.py --lang zig`"),
]


def load_contexts():
    info = rs.load_metadata()
    status = rs.load_status()
    formats = rs.load_formats()
    defs = rs.load_defs()
    vectors = json.loads((rs.HERE / "vectors.json").read_text(encoding="utf-8"))
    helpers, order = rs.load_helpers()
    ctxs = []
    for slug in sorted(info):
        crate = rs.NAME_OVERRIDES.get(slug, slug)
        row = dict(info[slug], slug=slug)
        tsv = status.get(slug, [slug, "", ""])[2]
        vec = vectors.get(tsv, []) if tsv.startswith("validate") else []
        ctxs.append(rs.Ctx(slug, crate, defs[slug], row, formats.get(rs.pascal(slug)), vec, helpers, order))
    return ctxs


def root_readme(ctxs):
    n_ids = len(ctxs)
    n_langs = len(LANG_META)
    n_check = sum(1 for c in ctxs if c.has_check)
    lang_table = rs.md_table(
        ["Language", "Directory suffix", "Generator", "Checker", "Differential test"],
        [[label, f"`-{suffix}`", gen, chk, dt] for suffix, label, gen, chk, dt in LANG_META],
    )
    id_table = rs.md_table(
        ["Identifier", "Country", "Name", "Validation", "Specification"],
        [
            [
                f"[`{c.crate}`]({c.crate}/)",
                rs.country_display(c.info),
                c.info["name_en"],
                "check digit" if c.has_check else "format and date only",
                f"[spec](specifications/{c.crate}-with-specifications/spec/index.md)",
            ]
            for c in ctxs
        ],
    )
    return f"""# National Personal Identifiers

Standalone validation libraries and language-neutral specifications for **{n_ids} national personal
identifiers** across **{n_langs} programming languages** ({n_ids * n_langs:,} packages in all):
national healthcare identifiers, social security and national insurance numbers, tax identification
numbers, national identity card numbers, and passport numbers.

Every implementation of an identifier follows the same specification and produces the exact same
result for every input — verified by differential testing against the Rust reference implementation.

## Design principles

- **Specification first.** Each identifier has a language-neutral specification in
  [`specifications/`](specifications/) with RFC 2119 requirements, step-by-step pseudocode,
  traceability tables, and machine-readable `test-vectors.json`, plus a tailored `spec/index.md`
  inside every language package.
- **Uniform, small API.** Every package provides `validate`, `is_valid`, `compact` (separator
  normalization), and a validated value type (with idiomatic casing per language).
- **Five fixed error kinds.** Every package reports the first rule broken using the same five
  error kinds: `Characters`, `Length`, `Checksum`, `Date`, and `Structure`.
- **Report, never repair.** Separators are normalized; invalid input is never trimmed, padded,
  re-cased, or guessed.
- **Standalone with zero runtime dependencies.** Packages share no code with each other; each
  carries its own error type and its own copy of only the helpers it uses (such as Luhn, Verhoeff,
  or calendar date checks).
- **Published rules only.** Check digits are verified for the {n_check} schemes with a published,
  verifiable algorithm; the remaining {n_ids - n_check} schemes check format and embedded date
  rules only. Rules and worked examples follow the Lily Design System national identifier
  components.
- **Privacy by design.** No package logs, stores, or transmits input, and error messages never echo
  any part of the rejected identifier.

## Repository layout

```text
.
├── <identifier>/
│   ├── README.md                    # Overview and links to all {n_langs} language packages
│   ├── <identifier>-c/              # Standalone C11 package
│   ├── <identifier>-cpp/            # Standalone C++17 header-only package
│   ├── ...                          # One standalone package per language ({n_langs} total)
│   └── <identifier>-zig/            # Standalone Zig package
├── specifications/
│   ├── README.md                    # Index of all {n_ids} language-neutral specifications
│   └── <identifier>-with-specifications/
├── generator/                       # Code, spec, test, and README generators and checkers
├── LICENSE.md
└── LICENSES/
```

## Languages

{lang_table}

## Working with this repository

All packages, specifications, and navigation READMEs are generated from the definitions in
[`generator/`](generator/). See [`generator/README.md`](generator/README.md) for the full
developer guide.

```sh
# Regenerate all 15 languages, specifications, and READMEs (or specific slugs/def-names)
generator/regenerate_all.sh [slug-or-def-name ...]

# Fast verification: generator tests, specifications, and 15-language differential tests
generator/check_all.sh --fast

# Full verification across all {n_ids * n_langs:,} packages and {n_ids} specifications
generator/check_all.sh

# Generator invariant tests and targeted per-language checks
python3 -I generator/test_generators.py
generator/check_rust.sh united-states-social-security-number/united-states-social-security-number-rust
generator/go/check.sh */*-go
generator/specifications/check.sh specifications/*-with-specifications

# Sync standalone packages and monorepo README to the Public Projects monorepo
generator/sync-langs-to-monorepo.sh
```

## Identifiers

{id_table}

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
"""


def specifications_readme(ctxs):
    table = rs.md_table(
        ["Specification", "Country", "Identifier", "Validation", "Test vectors"],
        [
            [
                f"[`{c.crate}-with-specifications`]({c.crate}-with-specifications/spec/index.md)",
                rs.country_display(c.info),
                c.info["name_en"],
                "check digit" if c.has_check else "format and date only",
                f"[JSON]({c.crate}-with-specifications/test-vectors.json)",
            ]
            for c in ctxs
        ],
    )
    return f"""# National Personal Identifier Specifications

Language-neutral, implementation-ready specifications for all **{len(ctxs)} national personal
identifiers**.

Each `<identifier>-with-specifications/` directory holds no code. It is the single specification
contract from which every language implementation is built and verified:

| File | Purpose |
|---|---|
| `README.md` | Package overview, implementation guide, and links to all 15 language packages. |
| `spec/index.md` | Entry point: summary, reading order, and conformance criteria. |
| `spec/identifier.md` | Country, ISO 3166 code, native name, description, where it is found, and references. |
| `spec/format.md` | Written format and `compact` normalization rules. |
| `spec/requirements.md` | Numbered, testable requirements in RFC 2119 language with stable IDs. |
| `spec/algorithm.md` | Step-by-step validation algorithm in language-neutral pseudocode. |
| `spec/test-vectors.md` | Worked examples and compact examples in Markdown. |
| `spec/traceability.md` | Mapping from each requirement ID to the vectors or inspections that verify it. |
| `spec/glossary.md` | Definitions of terms used across the specification. |
| `spec/decisions.md` | Architecture decision records (ADRs) for the scheme and family. |
| `spec/change-workflow.md` | Process for updating the specification and all implementations together. |
| `test-vectors.json` | Machine-readable test vectors matching `spec/test-vectors.md`. |

## Regenerate and check

```sh
python3 -I generator/specifications/generate_specifications.py
generator/specifications/check.sh specifications/*-with-specifications
```

`check.sh` validates YAML front matter, internal links and anchors, Markdown tables, algorithm
fragment completeness, consistency between `test-vectors.json` and `spec/test-vectors.md`, and
verifies every vector against the Rust reference crates.

## Specifications

{table}

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](../LICENSE.md).
"""


def identifier_readme(c):
    i = c.info
    impl_rows = []
    for suffix, label, _ in lc.LANGUAGES:
        pkg_name = f"{c.crate}-{suffix}"
        impl_rows.append([
            label,
            f"[`{pkg_name}`]({pkg_name}/)",
            f"[README]({pkg_name}/README.md)",
            f"[spec]({pkg_name}/spec/index.md)",
        ])
    impl_table = rs.md_table(["Language", "Package", "Documentation", "Package spec"], impl_rows)
    spec_dir = f"../specifications/{c.crate}-with-specifications"
    return f"""# {i['name_en']} ({i['country_en']})

Validate the **{i['name_en']}** of **{i['country_en']}**{rs.native_clause(i, trailing_dash=False)} across
{len(lc.LANGUAGES)} programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | {rs.country_display(i)}, ISO 3166 code `{i['iso']}` |
| Identifier | {i['name_en']} |
| Native name | {i['name']} |
| Example | {rs.code_cell(c.example)} (compact form {rs.code_cell(c.compact_example)}) |
| Check digit | {"yes, verified by every package" if c.has_check else "none published; format rules only"} |
| Error kinds reported | {", ".join(f"`{e}`" for e in c.errors)} |

{i['description']}

**Where to find it:** {i['where']}

## Format and validation rules

**Format:** {rs.md_doc(c.fmt or c.meta['doc'])}

**Rules:** {rs.md_doc(c.meta['doc'])}

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification]({spec_dir}/spec/index.md)
- [Algorithm (pseudocode)]({spec_dir}/spec/algorithm.md)
- [Test vectors (JSON)]({spec_dir}/test-vectors.json)
- [{c.title}]({c.url})

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

{impl_table}

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](../LICENSE.md).
"""


def monorepo_readme(ctxs):
    """Root README.md for the Public Projects monorepo (one package per identifier and language, plus specs)."""
    n_ids = len(ctxs)
    n_langs = len(LANG_META)
    n_pkgs = n_ids * n_langs
    n_specs = n_ids
    n_check = sum(1 for c in ctxs if c.has_check)
    suffix_rows = [[label, f"`<identifier>-with-{suffix}/`"] for suffix, label, _, _, _ in LANG_META]
    suffix_rows.append(["Specifications (language-neutral)", "`<identifier>-with-specifications/`"])
    suffix_table = rs.md_table(["Target", "Directory pattern"], suffix_rows)
    lang_links_order = [s for s, _, _, _, _ in LANG_META]
    id_rows = []
    for c in ctxs:
        pkg_links = " · ".join([
            f"[spec]({c.crate}-with-specifications/spec/index.md)",
            *[f"[{s}]({c.crate}-with-{s}/)" for s in lang_links_order],
        ])
        id_rows.append([
            f"`{c.crate}`",
            rs.country_display(c.info),
            c.info["name_en"],
            "check digit" if c.has_check else "format and date only",
            pkg_links,
        ])
    id_table = rs.md_table(["Identifier", "Country", "Name", "Validation", "Packages & specification"], id_rows)
    return f"""# Public Projects

Public Projects: public open source for the global good.

## National Personal Identifiers

This repository hosts standalone validation packages and language-neutral specifications for
**{n_ids} national personal identifiers** across **{n_langs} programming languages** ({n_pkgs:,}
language packages plus {n_specs} specification packages — {n_pkgs + n_specs:,} standalone
directories in all).

All `*-with-*` directories and this index are generated and synced from the
`publicprojects-io/identifiers` source repository (`generator/sync-langs-to-monorepo.sh`):

- **Specification first.** Each identifier has a language-neutral specification in
  `<identifier>-with-specifications/` (`spec/index.md`, `spec/requirements.md`,
  `spec/algorithm.md`, `test-vectors.json`) and a tailored `spec/index.md` inside every package.
- **Standalone with zero runtime dependencies.** Packages share no code with one another; each
  carries its own error type and its own copy of any helper functions it uses.
- **Behavioral parity.** All {n_langs} implementations of each identifier report the same first
  rule broken (`Characters`, `Length`, `Checksum`, `Date`, `Structure`) and pass differential
  testing against the Rust reference crates ({n_check} schemes with published check digits and
  {n_ids - n_check} schemes with format/date rules only).
- **Privacy by design.** Packages never log, store, or transmit input, and error descriptions never
  echo any part of the rejected value.

## Package layout

| Directory | Contents |
|---|---|
{chr(10).join(suffix_table.splitlines()[2:])}

The Public Projects website ([publicprojects.io](https://publicprojects.io)) lives in the
[`publicprojects-io.github.io/`](publicprojects-io.github.io/) subproject and is published to its
standalone GitHub Pages repository with `make publish-github-pages`.

## Identifiers ({n_ids})

{id_table}

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
"""


def main():
    args = sys.argv[1:]
    ctxs = load_contexts()
    if len(args) == 2 and args[0] == "--monorepo-readme":
        lc.write(Path(args[1]), monorepo_readme(ctxs))
        print(f"generated monorepo README at {args[1]}")
        return
    if args:
        raise SystemExit("Usage: generator/generate_readmes.py [--monorepo-readme PATH]")
    lc.write(ROOT / "README.md", root_readme(ctxs))
    lc.write(ROOT / "specifications" / "README.md", specifications_readme(ctxs))
    for c in ctxs:
        lc.write(ROOT / c.crate / "README.md", identifier_readme(c))
    print(f"generated root README, specifications README, and {len(ctxs)} identifier READMEs")


if __name__ == "__main__":
    main()
