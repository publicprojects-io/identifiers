# AGENTS.md

Instructions for AI coding agents working in `publicprojects-io/identifiers`.

## Architecture and golden rule

This repository holds standalone validation packages and language-neutral specifications for
**115 national personal identifiers** across **15 programming languages** (1,725 code packages
plus 115 specification packages, 1,840 standalone packages in all).

**Never hand-edit generated files** inside `<identifier>/`, `specifications/`, or root
`README.md`. All validator code, specs, worked vectors, workflows, and documentation are generated
from `generator/`:

- `generator/national-person-identifiers.tsv`, `generator/national-identifiers.tsv`,
  `generator/formats.txt`, `generator/vectors.json` — metadata and Lily Design System worked vectors
- `generator/defs/*.rs`, `generator/helpers.rs`, `generator/generate.py` — Rust reference
  implementations and crate generator
- `generator/<lang>/defs/*`, `generator/<lang>/helpers.*`, `generator/<lang>/generate_<lang>.py` —
  implementations and generators for the other 14 languages (`c`, `cpp`, `csharp`, `elixir`, `go`,
  `java`, `javascript`, `kotlin`, `php`, `python`, `ruby`, `swift`, `ts`, `zig`)
- `generator/specifications/algorithms/*.md`, `generator/specifications/generate_specifications.py`
  — language-neutral RFC 2119 specifications and `test-vectors.json`
- `generator/generate_readmes.py` — root `README.md`, `specifications/README.md`, identifier hub
  `README.md`s, and monorepo root `README.md` (`--monorepo-readme`)

For JavaScript and TypeScript tooling, always use **pnpm**, never `npm` or `yarn`.

## Regeneration and verification

```sh
# Regenerate all 15 languages, specifications, and READMEs
generator/regenerate_all.sh

# Generator self-tests, specification checks, and 15-language differential tests
generator/check_all.sh --fast

# Full check suite across all 1,725 packages and 115 specifications
generator/check_all.sh

# Sync standalone <identifier>-with-* packages to ../publicprojects
generator/sync-langs-to-monorepo.sh
```

Always clean temporary build/cache directories (`target/`, `.ruff_cache/`, `.mypy_cache/`,
`__pycache__/`) before syncing.
