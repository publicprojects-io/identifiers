---
title: "Test vectors: Identity Card Number (Ecuador)"
identifier: ecuador-cedula-de-identidad
version: 0.1.0
status: accepted
---

# Test vectors: Identity Card Number (Ecuador)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `1710034065` | `Ok` | `1710034065` |
| <a id="tv-2"></a>TV-2 | `1710034066` | `Checksum` | `1710034066` |
| <a id="tv-3"></a>TV-3 | `9910034065` | `Structure` | `9910034065` |
| <a id="tv-4"></a>TV-4 | `1760034065` | `Structure` | `1760034065` |
| <a id="tv-5"></a>TV-5 | `171003406` | `Length` | `171003406` |
| <a id="tv-6"></a>TV-6 | `171003406x` | `Characters` | `171003406x` |
| <a id="tv-7"></a>TV-7 | `3010034068` | `Ok` | `3010034068` |
| <a id="tv-8"></a>TV-8 | `2510034065` | `Structure` | `2510034065` |
| <a id="tv-9"></a>TV-9 | `§710034065` | `Characters` | `§710034065` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1710034065` | `1710034065` |
