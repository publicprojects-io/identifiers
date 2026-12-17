# Tasks

Task log and handoff record for `publicprojects-io/identifiers` (94 national personal identifiers across 15 programming languages and language-neutral specifications).

## Handoff summary — 2026-12-03

- **Source of truth**: `/Users/jph/git/publicprojects-io/identifiers` (branch `main`, initialized locally with `.gitignore`, `AGENTS.md`, `.github/workflows/ci.yml`, `LICENSE.md`, `LICENSES/`).
- **Synced monorepo**: `/Users/jph/git/publicprojects-io/publicprojects` holds all 1,504 standalone packages (`1,410` `<identifier>-with-<lang>/` across 15 languages + `94` `<identifier>-with-specifications/`), root `README.md`, and the tracked `publicprojects-io.github.io/` website subproject.
- **Website export**: `/Users/jph/git/publicprojects-io/publicprojects-io.github.io` is the derived standalone export clone updated via `make publish-github-pages` from `/Users/jph/git/publicprojects-io/publicprojects`.
- Never hand-edit generated files inside `<identifier>/`, `specifications/`, or root `README.md`; edit under `generator/` and run `generator/regenerate_all.sh`.

## Completed

- [x] **Bug fixes, validator parity, and edge-case test coverage.** Fixed generator/validator edge cases and added scheme-specific test coverage across the 94 identifier implementations.
- [x] **Standardize JavaScript and TypeScript tooling on pnpm.** Updated JS/TS generators, package metadata, `check.sh`, `check_all.sh`, and documentation to require `pnpm` rather than `npm` or `yarn`, enforced by `test_uses_pnpm_not_npm` in `generator/test_generators.py`.
- [x] **Add `AGENTS.md`, updated `README.md`, and `.github/workflows/ci.yml` across root and all 1,504 packages.** Added `/Users/jph/git/publicprojects-io/identifiers/AGENTS.md`, root `.github/workflows/ci.yml`, updated `generator/generate_readmes.py`, and wired all 16 generators (`lang_common.ci_workflow`) to emit idiomatic `.github/workflows/ci.yml` for every language package and specification package.
- [x] **Relicense `identifiers` and all 1,504 packages from `CC-BY-NC-SA-4.0` to `CC-BY-SA-4.0`.** Updated `LICENSE.md`, `LICENSES/cc-by-sa-4.0/index.md` (matching `publicprojects`), `generator/generate.py` (`LICENSE`), `generator/lang_common.py` (`copy_license` cleaning stale `LICENSES/` directories), and `generator/test_generators.py` (`test_licenses_cc_by_sa_4_0`), then regenerated all packages and READMEs.
- [x] **Parallelize sequential `check.sh` runners and pass full 15-language `generator/check_all.sh`.** Verified on 2026-12-03 (`exit 0`):
  - `generator/test_generators.py`: `Ran 14 tests ... OK`
  - `generator/specifications/check.sh`: `verified 962 vectors against the Rust crates`, `packages failing: 0 of 94`
  - `generator/difftest.py` and `generator/difftest_langs.py`: `881164 inputs across 94 identifiers` `all identical` across all 14 target languages vs Rust
  - Per-language `check.sh` (`rust`, `c`, `cpp`, `csharp`, `elixir`, `go`, `java`, `kotlin`, `php`, `python`, `ruby`, `swift`, `zig`, `typescript`, `javascript`): `packages failing: 0 of 94` for all 15 languages
- [x] **Initialize Git and commit `identifiers` locally.** Added root `.gitignore` and committed on `main` (`5bd084e`, `26653 files changed, 2814011 insertions(+)`).
- [x] **Sync relicensed packages to `publicprojects` and convert `publicprojects-io.github.io` into a tracked monorepo subproject.** Synced all 1,504 `CC-BY-SA-4.0` packages (`audit_monorepo.py`: `0` missing CI, `0` license issues, `0` artifacts), configured `Makefile` / `bin/publish-github-pages` / `spec/monorepo-github-pages/index.md`, imported `publicprojects-io.github.io` via `git subtree add`, added `National Personal Identifiers` to `publicprojects.io` (across `spec/index.md`, `projects.ts`, `stats.json`, `digital-health-teams/+page.svelte`, `ProjectFilter.dom.test.ts`, and all 44 `locales/*/messages.json` catalogues), and verified `pnpm run check` (`0 errors and 0 warnings`), `pnpm run coverage` (`11 passed (11)`, `200 passed (200)`, `100%` Stmts/Funcs/Lines), and `I18N_STRICT=1 pnpm run build` (`0` missing translations).

- [x] **Add 21 national personal identifiers (94 → 115; 1,725 code packages + 115 specifications).** Researched 31 candidates (`research-candidate-identifiers.md`) and added: Algeria NIN, Kuwait Civil ID, Jordan National Number, Angola BI, Azerbaijan FİN and VÖEN, India ABHA number and PAN, Kenya KRA PIN, Kyrgyzstan PIN, Libya National Number, Mozambique NUIT, Mongolia registration number, Philippines PhilSys Card Number, Qatar QID, Georgia personal number, Senegal ECOWAS card number and NIN, Uganda NIN, Zambia NRC, Zimbabwe national registration number. Rust defs in `generator/defs/4-world.rs`, 14 language ports in `generator/<lang>/defs/4-world.*`, 21 algorithm fragments. Kuwait (mod 11), Mozambique (mod 11) and Zimbabwe (mod 23) enforce community-derived check algorithms, documented as unofficial; the others check structure, embedded dates and category digits only. Verified on 2026-12-17: per-language `check.sh` `packages failing: 0 of 21` for all 15 languages, `generator/check_all.sh --fast` exit 0 (14 generator tests OK, `verified 1102 vectors`, `packages failing: 0 of 115`, `1027267 inputs across 115 identifiers` all identical across 14 languages). Full `generator/check_all.sh` exit 0 on 2026-12-17: `packages failing: 0 of 115` for all 15 languages.

## Open

- [ ] **Sync the 21 new identifiers to `publicprojects` and refresh website counts.** Run `generator/sync-langs-to-monorepo.sh`, then update the identifier counts on publicprojects.io.
- [ ] **Remaining candidates.** Botswana Omang (needs a primary source), Nepal NIN (official length unconfirmed), Guinea NIFp (read the DGI "Cahier de Charges NIF" to confirm Luhn), Mongolia/Kyrgyzstan/Libya check-digit algorithms if ever published. Skipped by decision: Afghanistan e-Tazkira, Sudan, Somalia, Iraq, Rwanda, Kenya Maisha Namba, Guinea NPI.

- [ ] **Create and push remote repository `publicprojects-io/identifiers`.** Add the remote origin(s) and push `main` (`5bd084e` + `tasks.md`) once the remote repository is created.
- [ ] **Native-speaker review of draft `National Personal Identifiers` website translations.** Have first-language speakers review the 4 new translation entries across the 44 catalogues in `publicprojects/publicprojects-io.github.io/locales/*/messages.json`.
- [ ] **Publish standalone identifier packages and refresh website stats.** If/when publishing individual language packages to public registries (crates.io, npm, PyPI, RubyGems, NuGet, Maven Central, Hex, pkg.go.dev, Packagist), refresh `publicprojects-io.github.io/src/lib/data/stats.json` with `pnpm stats`.
