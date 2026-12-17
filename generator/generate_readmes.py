#!/usr/bin/env python3
"""Generate repository navigation READMEs from the identifier metadata and Rust definitions.

Writes:
  README.md                 Repository overview, 15-language matrix, workflow, identifier index
  <crate>/README.md         Per-identifier hub (the README of the identifier's own repository),
                            linking to its 15 language packages and its specification

With IDENTIFIERS_ROOT set to one identifier's repository, writes only that repository's README.md.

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
    vectors = rs.load_vectors()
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
        ["Language", "Package directory", "Generator", "Checker", "Differential test"],
        [[label, f"`implementations/{suffix}/`", gen, chk, dt] for suffix, label, gen, chk, dt in LANG_META],
    )
    id_table = rs.md_table(
        ["Identifier", "Country", "Name", "Validation", "Specification"],
        [
            [
                f"[`{c.crate}`]({c.crate}/)",
                rs.country_display(c.info),
                c.info["name_en"],
                "check digit" if c.has_check else "format and date only",
                f"[spec]({c.crate}/specifications/spec/index.md)",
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

- **One owner per identifier.** Each identifier directory is the content of that identifier's own
  repository, `publicprojects-io/<identifier>`: its inputs (`identifier.toml`, `defs/`), its
  {n_langs} language packages and its specification, administered by its own owner team.
- **Specification first.** Each identifier has a language-neutral specification in
  `<identifier>/specifications/` with RFC 2119 requirements, step-by-step pseudocode,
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

Each `<identifier>/` directory is exactly what that identifier's own repository holds.

```text
.
├── <identifier>/                    # publicprojects-io/<identifier>, owned by its owner team
│   ├── identifier.toml              # hand-written: metadata, owner team, worked vectors
│   ├── defs/                        # hand-written: the validator in each language
│   │   ├── rust.rs  python.py  …    # one file per language ({n_langs} in all)
│   │   └── algorithm.md             # the specification's algorithm fragment
│   ├── README.md                    # generated: overview and links
│   ├── implementations/             # generated: one standalone package per language
│   │   ├── c/  cpp/  csharp/  …
│   │   └── zig/
│   ├── specifications/              # generated: the language-neutral specification
│   ├── .github/workflows/           # generated: one CI workflow per package
│   ├── LICENSE.md
│   └── LICENSES/
├── generator/                       # shared generators, helpers, templates and checkers
├── LICENSE.md
└── LICENSES/
```

## Languages

{lang_table}

## Working with this repository

All packages, specifications, and navigation READMEs are generated by
[`generator/`](generator/) from each identifier's `identifier.toml` and `defs/`. See
[`generator/README.md`](generator/README.md) for the full developer guide.

```sh
# Regenerate all 15 languages, specifications, and READMEs (or specific slugs/crates)
generator/regenerate_all.sh [slug-or-def-name ...]

# Fast verification: generator tests, specifications, and 15-language differential tests
generator/check_all.sh --fast

# Full verification across all {n_ids * n_langs:,} packages and {n_ids} specifications
generator/check_all.sh

# Generator invariant tests and targeted per-language checks
python3 -I generator/test_generators.py
generator/check_rust.sh united-states-social-security-number/implementations/rust
generator/go/check.sh */implementations/go
generator/specifications/check.sh

# Sync every identifier directory and the monorepo README to the Public Projects monorepo
generator/sync-langs-to-monorepo.sh
```

## Identifiers

{id_table}

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
"""


def identifier_readme(c):
    i = c.info
    owner = rs.load_identifiers()[c.slug][1].get("owner_team", "")
    impl_rows = []
    for suffix, label, _ in lc.LANGUAGES:
        pkg = f"implementations/{suffix}"
        impl_rows.append([
            label,
            f"[`{pkg}/`]({pkg}/)",
            f"[README]({pkg}/README.md)",
            f"[spec]({pkg}/spec/index.md)",
        ])
    impl_table = rs.md_table(["Language", "Package", "Documentation", "Package spec"], impl_rows)
    spec_dir = "specifications"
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

## Repository and ownership

This is the repository [`publicprojects-io/{c.crate}`]({rs.REPOSITORY.format(crate=c.crate)}),
administered by the `{owner}` team. Its hand-written inputs are `identifier.toml` (names,
description, references and worked vectors) and `defs/` (the validator in each language and the
specification's algorithm fragment); everything else is generated from them by the shared
generator in [`publicprojects-io/identifiers`](https://github.com/publicprojects-io/identifiers).
Change the inputs, regenerate, and every package and the specification change together.

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

{rs.LICENSE.replace(" OR ", ", ")}; see [LICENSE.md](LICENSE.md).
"""


def monorepo_readme(ctxs):
    """Root README.md for the Public Projects monorepo (one package per identifier and language, plus specs)."""
    n_ids = len(ctxs)
    n_langs = len(LANG_META)
    n_pkgs = n_ids * n_langs
    n_specs = n_ids
    n_check = sum(1 for c in ctxs if c.has_check)
    suffix_rows = [[label, f"`<identifier>/implementations/{suffix}/`"] for suffix, label, _, _, _ in LANG_META]
    suffix_rows.append(["Specifications (language-neutral)", "`<identifier>/specifications/`"])
    suffix_table = rs.md_table(["Target", "Directory pattern"], suffix_rows)
    lang_links_order = [s for s, _, _, _, _ in LANG_META]
    id_rows = []
    for c in ctxs:
        pkg_links = " · ".join([
            f"[spec]({c.crate}/specifications/spec/index.md)",
            *[f"[{s}]({c.crate}/implementations/{s}/)" for s in lang_links_order],
        ])
        id_rows.append([
            f"[`{c.crate}`]({c.crate}/)",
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
packages in all), one directory per identifier.

Every identifier directory and this index are synced from the `publicprojects-io/identifiers`
source repository (`generator/sync-langs-to-monorepo.sh`). Each identifier directory is also its
own repository, `publicprojects-io/<identifier>`, administered by that identifier's owner team:

- **Specification first.** Each identifier has a language-neutral specification in
  `<identifier>/specifications/` (`spec/index.md`, `spec/requirements.md`,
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
    if not rs.single_identifier():
        lc.write(ROOT / "README.md", root_readme(ctxs))
    for c in ctxs:
        lc.write(rs.identifier_dir(c.crate) / "README.md", identifier_readme(c))
    print(f"generated {'' if rs.single_identifier() else 'root README and '}{len(ctxs)} identifier READMEs")


if __name__ == "__main__":
    main()
