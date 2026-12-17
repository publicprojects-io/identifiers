---
title: "Test vectors: Unique Population Registry Code (CURP) (Mexico)"
identifier: mexico-clave-unica-de-registro-de-poblacion
version: 0.1.0
status: accepted
---

# Test vectors: Unique Population Registry Code (CURP) (Mexico)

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
| <a id="tv-1"></a>TV-1 | `GODE561231HDFRRN00` | `Ok` | `GODE561231HDFRRN00` |
| <a id="tv-2"></a>TV-2 | `HEGG560427MVZRRL04` | `Ok` | `HEGG560427MVZRRL04` |
| <a id="tv-3"></a>TV-3 | `GODE561231HDFRRN0` | `Length` | `GODE561231HDFRRN0` |
| <a id="tv-4"></a>TV-4 | `0ODE561231HDFRRN00` | `Structure` | `0ODE561231HDFRRN00` |
| <a id="tv-5"></a>TV-5 | `GODE560231HDFRRN00` | `Date` | `GODE560231HDFRRN00` |
| <a id="tv-6"></a>TV-6 | `AODE561231HDFRRN00` | `Checksum` | `AODE561231HDFRRN00` |
| <a id="tv-7"></a>TV-7 | `GODE560229XDFRRN04` | `Ok` | `GODE560229XDFRRN04` |
| <a id="tv-8"></a>TV-8 | `GODE561231ÑDFRRN00` | `Structure` | `GODE561231ÑDFRRN00` |
| <a id="tv-9"></a>TV-9 | `GODE561231ZDFRRN00` | `Structure` | `GODE561231ZDFRRN00` |
| <a id="tv-10"></a>TV-10 | `§ODE561231HDFRRN00` | `Characters` | `§ODE561231HDFRRN00` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `GODE561231HDFRRN00` | `GODE561231HDFRRN00` |
