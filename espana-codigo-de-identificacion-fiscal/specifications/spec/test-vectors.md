---
title: "Test vectors: Tax Identification Number (Spain)"
identifier: espana-codigo-de-identificacion-fiscal
version: 0.1.0
status: accepted
---

# Test vectors: Tax Identification Number (Spain)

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
| <a id="tv-1"></a>TV-1 | `12345678Z` | `Ok` | `12345678Z` |
| <a id="tv-2"></a>TV-2 | `00000000T` | `Ok` | `00000000T` |
| <a id="tv-3"></a>TV-3 | `00000022E` | `Ok` | `00000022E` |
| <a id="tv-4"></a>TV-4 | `12345678A` | `Checksum` | `12345678A` |
| <a id="tv-5"></a>TV-5 | `12345678U` | `Checksum` | `12345678U` |
| <a id="tv-6"></a>TV-6 | `1234567Z` | `Length` | `1234567Z` |
| <a id="tv-7"></a>TV-7 | `12345678z` | `Characters` | `12345678z` |
| <a id="tv-8"></a>TV-8 | `X2345678Z` | `Structure` | `X2345678Z` |
| <a id="tv-9"></a>TV-9 | `99111222J` | `Ok` | `99111222J` |
| <a id="tv-10"></a>TV-10 | `99111222M` | `Checksum` | `99111222M` |
| <a id="tv-11"></a>TV-11 | `§2345678Z` | `Characters` | `§2345678Z` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `12345678Z` | `12345678Z` |
