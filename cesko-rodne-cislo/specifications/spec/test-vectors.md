---
title: "Test vectors: Birth Number / National Identification Number (Czech Republic)"
identifier: cesko-rodne-cislo
version: 0.1.1
status: accepted
---

# Test vectors: Birth Number / National Identification Number (Czech Republic)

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
| <a id="tv-1"></a>TV-1 | `736028/5163` | `Ok` | `7360285163` |
| <a id="tv-2"></a>TV-2 | `710319/2745` | `Ok` | `7103192745` |
| <a id="tv-3"></a>TV-3 | `535319/123` | `Ok` | `535319123` |
| <a id="tv-4"></a>TV-4 | `710319/2746` | `Checksum` | `7103192746` |
| <a id="tv-5"></a>TV-5 | `711319/2745` | `Date` | `7113192745` |
| <a id="tv-6"></a>TV-6 | `710319/123` | `Structure` | `710319123` |
| <a id="tv-7"></a>TV-7 | `71031927` | `Length` | `71031927` |
| <a id="tv-8"></a>TV-8 | `530101/123` | `Ok` | `530101123` |
| <a id="tv-9"></a>TV-9 | `540101/123` | `Structure` | `540101123` |
| <a id="tv-10"></a>TV-10 | `047101/0012` | `Ok` | `0471010012` |
| <a id="tv-11"></a>TV-11 | `800101/0040` | `Ok` | `8001010040` |
| <a id="tv-12"></a>TV-12 | `010229/0016` | `Date` | `0102290016` |
| <a id="tv-13"></a>TV-13 | `736028/5164` | `Checksum` | `7360285164` |
| <a id="tv-14"></a>TV-14 | `§36028/5163` | `Characters` | `§360285163` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `736028/5163` | `7360285163` |
| <a id="cv-2"></a>CV-2 | `710319/2745` | `7103192745` |
| <a id="cv-3"></a>CV-3 | `535319/123` | `535319123` |
| <a id="cv-4"></a>CV-4 | `710319/2746` | `7103192746` |
| <a id="cv-5"></a>CV-5 | `711319/2745` | `7113192745` |
| <a id="cv-6"></a>CV-6 | `710319/123` | `710319123` |
| <a id="cv-7"></a>CV-7 | `530101/123` | `530101123` |
| <a id="cv-8"></a>CV-8 | `540101/123` | `540101123` |
| <a id="cv-9"></a>CV-9 | `047101/0012` | `0471010012` |
| <a id="cv-10"></a>CV-10 | `800101/0040` | `8001010040` |
| <a id="cv-11"></a>CV-11 | `010229/0016` | `0102290016` |
| <a id="cv-12"></a>CV-12 | `736028/5164` | `7360285164` |
