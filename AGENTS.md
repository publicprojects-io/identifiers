# AGENTS.md

Instructions for AI coding agents working in `publicprojects-io/identifiers`.

## Architecture and golden rule

This repository holds standalone validation packages and language-neutral specifications for
**115 national personal identifiers** across **15 programming languages** (1,725 code packages
plus 115 specification packages, 1,840 standalone packages in all).

Each identifier has its own directory, `<crate>/`, which is exactly the content of that
identifier's own repository `publicprojects-io/<crate>` (one owner team per identifier):

```text
<crate>/
├── identifier.toml        hand-written: metadata, owner_team, Lily Design System worked vectors
├── defs/                  hand-written: rust.rs, c.c, cpp.cpp, csharp.cs, elixir.ex, go.go,
│                          java.java, javascript.js, kotlin.kt, php.php, python.py, ruby.rb,
│                          swift.swift, typescript.ts, zig.zig, and algorithm.md
├── implementations/<lang>/  generated: 15 standalone packages
├── specifications/        generated: the language-neutral specification
├── README.md, Package.swift, composer.json, .github/workflows/<lang>.yml, LICENSE.md, LICENSES/
```

**Edit only the hand-written inputs** (`identifier.toml`, `defs/`) and the shared generator in
`generator/`; **never hand-edit generated files** (`implementations/`, `specifications/`,
`README.md`, the root manifests and workflows, and the root `README.md`). Regenerate instead.
The shared generator:

- `generator/helpers.rs`, `generator/generate.py` — Rust shared helpers and crate generator (the
  reference implementation)
- `generator/<lang>/helpers.*`, `generator/<lang>/generate_<lang>.py` — helpers and generators for
  the other 14 languages (`c`, `cpp`, `csharp`, `elixir`, `go`, `java`, `javascript`,
  `kotlin`, `php`, `python`, `ruby`, `swift`, `ts`, `zig`)
- `generator/specifications/generate_specifications.py` — language-neutral RFC 2119
  specifications and `test-vectors.json`
- `generator/generate_readmes.py` — root `README.md`, identifier hub `README.md`s, and monorepo
  root `README.md` (`--monorepo-readme`)

Package names on the registries do not depend on the layout: only paths and URLs do. Release tags
take the form `implementations/<lang>/v<version>` (Go's subdirectory module form).

For JavaScript and TypeScript tooling, always use **pnpm**, never `npm` or `yarn`.

## Regeneration and verification

```sh
# Regenerate all 15 languages, specifications, and READMEs
generator/regenerate_all.sh

# Generator self-tests, specification checks, and 15-language differential tests
generator/check_all.sh --fast

# Full check suite across all 1,725 packages and 115 specifications
generator/check_all.sh

# Sync every <identifier>/ directory to ../publicprojects
generator/sync-langs-to-monorepo.sh
```

Always clean temporary build/cache directories (`target/`, `.ruff_cache/`, `.mypy_cache/`,
`__pycache__/`) before syncing.
