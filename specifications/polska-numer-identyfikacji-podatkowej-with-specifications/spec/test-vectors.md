---
title: "Test vectors: Tax Identification Number (NIP) (Poland)"
identifier: polska-numer-identyfikacji-podatkowej
version: 0.1.0
status: accepted
---

# Test vectors: Tax Identification Number (NIP) (Poland)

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
| <a id="tv-1"></a>TV-1 | `123-456-32-18` | `Ok` | `1234563218` |
| <a id="tv-2"></a>TV-2 | `526-025-02-74` | `Ok` | `5260250274` |
| <a id="tv-3"></a>TV-3 | `526-025-02` | `Length` | `52602502` |
| <a id="tv-4"></a>TV-4 | `0234563218` | `Checksum` | `0234563218` |
| <a id="tv-5"></a>TV-5 | `§23-456-32-18` | `Characters` | `§234563218` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `123-456-32-18` | `1234563218` |
| <a id="cv-2"></a>CV-2 | `526-025-02-74` | `5260250274` |
| <a id="cv-3"></a>CV-3 | `526-025-02` | `52602502` |
