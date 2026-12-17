# Identifier Package & Specification Generator

This directory contains the shared code generators, helpers, specification
generators, verification scripts, differential test harnesses, and monorepo sync scripts for all
115 national personal identifiers across 15 programming languages.

## Architecture

Every generated package is **standalone** (zero runtime dependencies, no shared code across
packages). Sharing happens only here, at generation time:

1. **Per-identifier inputs (one directory per identifier, `<crate>/` at the repository root).**
   Each `<crate>/` directory is the content of that identifier's own repository,
   `publicprojects-io/<crate>`, administered by its owner team. It holds the hand-written
   inputs, and the generators write everything else beside them:
   - `identifier.toml` — the crate name, owner team, country (endonym, English, ISO 3166 code),
     identifier names, reference link, description, where it is found, format note, Lily Design
     System status, and the worked test vectors.
   - `defs/rust.rs` — the Rust reference validator, compaction note, canonical examples and extra
     unit tests, in one `// ==== <slug>` section.
   - `defs/<lang>.<ext>` — the same validator in each of the other 14 languages (`c.c`,
     `cpp.cpp`, `csharp.cs`, `elixir.ex`, `go.go`, `java.java`, `javascript.js`, `kotlin.kt`,
     `php.php`, `python.py`, `ruby.rb`, `swift.swift`, `typescript.ts`, `zig.zig`).
   - `defs/algorithm.md` — the specification's step-by-step pseudocode fragment.
   - Generated: `implementations/<lang>/` (15 packages), `specifications/`, `README.md`,
     `.github/workflows/<lang>.yml` (one per package, path-filtered), root `Package.swift` and
     `composer.json` (so SwiftPM and Composer can install from the repository URL), and licences.
   Set `IDENTIFIERS_ROOT` to one identifier repository to run any generator on that repository alone.
2. **Shared reference helpers:**
   - `helpers.rs` — reusable private helpers (`strip_separators`, `luhn_valid`, `verhoeff_valid`,
     `is_calendar_date`, etc.), copied into a crate only when called.
   - `core-reference.rs` — reference design document for the core error type and helpers.
3. **Shared generator utilities (`lang_common.py`):**
   - Loads Rust metadata and `Ctx` objects from `generate.py` so names, prose, error kinds,
     examples, and worked vectors cannot drift between languages.
   - Provides `package_dir(crate, lang)`, `package_dirs(lang)`, helper dependency resolution, and
     shared README / `spec/index.md` templates.
4. **Per-language generators (`<lang>/` and `generate.py`):**
   - Rust lives at the top level (`generate.py`, `helpers.rs`, `check_rust.sh`).
   - Each of the other 14 languages lives in its own subdirectory (`c`, `cpp`, `csharp`, `elixir`,
     `go`, `java`, `javascript`, `kotlin`, `php`, `python`, `ruby`, `swift`, `ts`, `zig`) with:
     - `FORMAT.md` — conventions and def-file syntax for that language.
     - `helpers.<ext>` — language-specific copies of the shared helpers.
     - `generate_<lang>.py` — generates `<crate>/implementations/<lang>/` and `<crate>/.github/workflows/<lang>.yml`.
     - `check.sh` — compiles, lints, type-checks, and tests generated packages; exits non-zero if
       any package fails.
     - `difftest_runner.py` — plugin runner used by `difftest_langs.py` (C#, Java, and Go runners
       are built into `difftest_langs.py`; TypeScript uses `difftest.py`).
5. **Language-neutral specifications (`specifications/`):**
   - `spec_defs.py` — parser and linter for algorithm fragments.
   - `generate_specifications.py` — generates `<crate>/specifications/` from `<crate>/defs/algorithm.md`.
   - `check_specifications.py` / `check.sh` — validates Markdown structure, links, anchors, tables,
     algorithm fragments, `test-vectors.json`, and checks every vector against the Rust crates.
6. **Navigation READMEs (`generate_readmes.py`):**
   - Generates the root [`README.md`](../README.md) and every `<crate>/README.md` hub page.

## Common commands

Run all commands from the repository root.

### Regenerate packages and docs

```sh
# Regenerate all 15 languages, specifications, and READMEs (or specific slugs/crates)
generator/regenerate_all.sh [slug-or-crate ...]

# Rust reference crates (all or specific slugs/crates)
python3 -I generator/generate.py [slug-or-crate ...]

# Any other language (replace <lang> with c, cpp, csharp, elixir, go, java,
# javascript, kotlin, php, python, ruby, swift, ts, or zig)
python3 -I generator/<lang>/generate_<lang>.py [slug-or-crate ...]

# Language-neutral specifications
python3 -I generator/specifications/generate_specifications.py [slug-or-crate ...]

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

generator/check_rust.sh */implementations/rust
generator/c/check.sh */implementations/c
generator/cpp/check.sh */implementations/cpp
generator/csharp/check.sh */implementations/csharp
generator/elixir/check.sh */implementations/elixir
generator/go/check.sh */implementations/go
generator/java/check.sh */implementations/java
generator/javascript/check.sh */implementations/javascript
generator/kotlin/check.sh */implementations/kotlin
generator/php/check.sh */implementations/php
generator/python/check.sh */implementations/python
generator/ruby/check.sh */implementations/ruby
generator/swift/check.sh */implementations/swift
generator/ts/check.sh TOOLS_DIR */implementations/typescript
generator/zig/check.sh */implementations/zig
generator/specifications/check.sh
```

You can also list the package directories of one language, for all or some identifiers:

```sh
python3 -I generator/lang_common.py go [slug-or-crate ...]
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
# Copy every identifier directory to <monorepo>/<crate>/ and regenerate the monorepo README
generator/sync-langs-to-monorepo.sh [monorepo-dir]
```

## Making a rule change

1. Update the Rust reference validator in `<crate>/defs/rust.rs` (and `<crate>/identifier.toml`
   if metadata or vectors changed).
2. Update the algorithm fragment in `<crate>/defs/algorithm.md`.
3. Update the validator in each language's `<crate>/defs/<lang>.<ext>`.
4. Regenerate all languages, specifications, and READMEs.
5. Run the per-language check scripts, `generator/specifications/check.sh`, `difftest.py`, and
   `difftest_langs.py`.
