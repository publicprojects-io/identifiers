# Identifier Package & Specification Generator

This directory contains the single-source-of-truth definitions, code generators, specification
generators, verification scripts, differential test harnesses, and monorepo sync scripts for all
115 national personal identifiers across 15 programming languages.

## Architecture

Every generated package is **standalone** (zero runtime dependencies, no shared code across
packages). Sharing happens only here, at generation time:

1. **Metadata and reference validators (single source of truth):**
   - `national-person-identifiers.tsv` — country names (endonym and English), ISO 3166 codes,
     identifier names, Wikipedia/reference links, descriptions, and where to find each identifier.
   - `national-identifiers.tsv` — mapping from slug to Lily Design System validator names.
   - `formats.txt` — human-readable format descriptions for each identifier.
   - `vectors.json` — worked test vectors imported from Lily Design System validators.
   - `defs/*.rs` — Rust validator implementations, compaction notes, canonical examples, and extra
     unit tests (`1-europe.rs`, `2-world.rs`, `3-format.rs`).
   - `helpers.rs` — reusable private helpers (`strip_separators`, `luhn_valid`, `verhoeff_valid`,
     `is_calendar_date`, etc.), copied into a crate only when called.
   - `core-reference.rs` — reference design document for the core error type and helpers.
2. **Shared generator utilities (`lang_common.py`):**
   - Loads Rust metadata and `Ctx` objects from `generate.py` so names, prose, error kinds,
     examples, and worked vectors cannot drift between languages.
   - Provides `package_dir(crate, lang)`, `package_dirs(lang)`, helper dependency resolution, and
     shared README / `spec/index.md` templates.
3. **Per-language generators (`<lang>/` and `generate.py`):**
   - Rust lives at the top level (`generate.py`, `defs/`, `helpers.rs`, `check_rust.sh`).
   - Each of the other 14 languages lives in its own subdirectory (`c`, `cpp`, `csharp`, `elixir`,
     `go`, `java`, `javascript`, `kotlin`, `php`, `python`, `ruby`, `swift`, `ts`, `zig`) with:
     - `FORMAT.md` — conventions and def-file syntax for that language.
     - `defs/` — validator implementations and extra tests in that language.
     - `helpers.<ext>` — language-specific copies of the shared helpers.
     - `generate_<lang>.py` — generates `<crate>/<crate>-<lang>/`.
     - `check.sh` — compiles, lints, type-checks, and tests generated packages; exits non-zero if
       any package fails.
     - `difftest_runner.py` — plugin runner used by `difftest_langs.py` (C#, Java, and Go runners
       are built into `difftest_langs.py`; TypeScript uses `difftest.py`).
4. **Language-neutral specifications (`specifications/`):**
   - `algorithms/*.md` — step-by-step pseudocode fragments for all 111 validator defs.
   - `spec_defs.py` — parser and linter for algorithm fragments.
   - `generate_specifications.py` — generates `specifications/<crate>-with-specifications/`.
   - `check_specifications.py` / `check.sh` — validates Markdown structure, links, anchors, tables,
     algorithm fragments, `test-vectors.json`, and checks every vector against the Rust crates.
5. **Navigation READMEs (`generate_readmes.py`):**
   - Generates the root [`README.md`](../README.md), [`specifications/README.md`](../specifications/README.md),
     and every `<crate>/README.md` hub page.

## Common commands

Run all commands from the repository root.

### Regenerate packages and docs

```sh
# Regenerate all 15 languages, specifications, and READMEs (or specific slugs/def-names)
generator/regenerate_all.sh [slug-or-def-name ...]

# Rust reference crates (all or specific slugs/crates)
python3 -I generator/generate.py [slug-or-crate ...]

# Any other language (replace <lang> with c, cpp, csharp, elixir, go, java,
# javascript, kotlin, php, python, ruby, swift, ts, or zig)
python3 -I generator/<lang>/generate_<lang>.py [slug-or-def-name ...]

# Language-neutral specifications
python3 -I generator/specifications/generate_specifications.py [slug-or-def-name ...]

# Root, specifications, and per-identifier hub READMEs
python3 -I generator/generate_readmes.py
```

### Run checks

Every `check.sh` (and `check_rust.sh`) prints `packages failing: X of N` and exits non-zero when
`X > 0`, removing build outputs afterwards. Note that JavaScript/TypeScript `check.sh` and README
install instructions use `pnpm` (set `TS_TOOLS` to share a `node_modules` install across both):

```sh
# Fast verification: generator self-tests, specifications, and 15-language differential tests
generator/check_all.sh --fast

# Full verification (adds all 15 per-language check.sh suites)
generator/check_all.sh

# Generator unit & invariant self-tests
python3 -I generator/test_generators.py

generator/check_rust.sh */*-rust
generator/c/check.sh */*-c
generator/cpp/check.sh */*-cpp
generator/csharp/check.sh */*-csharp
generator/elixir/check.sh */*-elixir
generator/go/check.sh */*-go
generator/java/check.sh */*-java
generator/javascript/check.sh */*-javascript
generator/kotlin/check.sh */*-kotlin
generator/php/check.sh */*-php
generator/python/check.sh */*-python
generator/ruby/check.sh */*-ruby
generator/swift/check.sh */*-swift
generator/ts/check.sh TOOLS_DIR */*-typescript
generator/zig/check.sh */*-zig
generator/specifications/check.sh specifications/*-with-specifications
```

You can also list the package directories corresponding to a specific Rust def file:

```sh
python3 -I generator/lang_common.py go 1-europe.rs
```

### Differential testing

Differential tests feed hundreds of thousands of mutated, multi-byte, boundary, and random inputs
into both the Rust reference crate and each target language, failing on any difference in
`validate` or `compact`:

```sh
# Rust vs TypeScript
python3 -I generator/difftest.py [identifier ...]

# Rust vs any combination of the other 13 languages (prefers host kotlinc/php when available)
python3 -I generator/difftest_langs.py --lang c,cpp,csharp,elixir,go,java,javascript,kotlin,php,python,ruby,swift,zig [identifier ...]
```

### Sync to the Public Projects monorepo

```sh
# Sync all 15 languages and specifications
generator/sync-langs-to-monorepo.sh [monorepo-dir]

# Sync Rust and TypeScript only
generator/sync-to-monorepo.sh [monorepo-dir]
```

## Making a rule change

1. Update the Rust reference validator in `generator/defs/*.rs` (and `formats.txt` /
   `national-person-identifiers.tsv` / `vectors.json` if metadata or vectors changed).
2. Update the matching algorithm fragment in `generator/specifications/algorithms/<def-name>.md`.
3. Update the validator in each language's `generator/<lang>/defs/`.
4. Regenerate all languages, specifications, and READMEs.
5. Run the per-language check scripts, `generator/specifications/check.sh`, `difftest.py`, and
   `difftest_langs.py`.
