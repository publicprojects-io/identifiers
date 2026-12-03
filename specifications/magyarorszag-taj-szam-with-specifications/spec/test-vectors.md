---
title: "Test vectors: Social Security Identification Sign (TAJ) (Hungary)"
identifier: magyarorszag-taj-szam
version: 0.1.0
status: accepted
---

# Test vectors: Social Security Identification Sign (TAJ) (Hungary)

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
| <a id="tv-1"></a>TV-1 | `111 111 110` | `Ok` | `111111110` |
| <a id="tv-2"></a>TV-2 | `123 456 788` | `Ok` | `123456788` |
| <a id="tv-3"></a>TV-3 | `123 456 789` | `Checksum` | `123456789` |
| <a id="tv-4"></a>TV-4 | `123 456 78` | `Length` | `12345678` |
| <a id="tv-5"></a>TV-5 | `123 456 78x` | `Characters` | `12345678x` |
| <a id="tv-6"></a>TV-6 | `111 111 111` | `Checksum` | `111111111` |
| <a id="tv-7"></a>TV-7 | `§11 111 110` | `Characters` | `§11111110` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `111 111 110` | `111111110` |
| <a id="cv-2"></a>CV-2 | `123 456 788` | `123456788` |
| <a id="cv-3"></a>CV-3 | `123 456 789` | `123456789` |
| <a id="cv-4"></a>CV-4 | `123 456 78` | `12345678` |
| <a id="cv-5"></a>CV-5 | `123 456 78x` | `12345678x` |
| <a id="cv-6"></a>CV-6 | `111 111 111` | `111111111` |
