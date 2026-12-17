---
title: "Test vectors: Taxpayer Registration Card Number (RNOKPP) (Ukraine)"
identifier: ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
version: 0.1.0
status: accepted
---

# Test vectors: Taxpayer Registration Card Number (RNOKPP) (Ukraine)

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
| <a id="tv-1"></a>TV-1 | `3006321856` | `Ok` | `3006321856` |
| <a id="tv-2"></a>TV-2 | `300632185` | `Length` | `300632185` |
| <a id="tv-3"></a>TV-3 | `0006321856` | `Checksum` | `0006321856` |
| <a id="tv-4"></a>TV-4 | `§006321856` | `Characters` | `§006321856` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `3006321856` | `3006321856` |
