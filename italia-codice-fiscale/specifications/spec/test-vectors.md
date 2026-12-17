---
title: "Test vectors: Italian Fiscal Code (CF) (Italy)"
identifier: italia-codice-fiscale
version: 0.1.1
status: accepted
---

# Test vectors: Italian Fiscal Code (CF) (Italy)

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
| <a id="tv-1"></a>TV-1 | `RSSMRA85T10A562S` | `Ok` | `RSSMRA85T10A562S` |
| <a id="tv-2"></a>TV-2 | `RSSMRA85T10A562T` | `Checksum` | `RSSMRA85T10A562T` |
| <a id="tv-3"></a>TV-3 | `RSSMRA85F10A562S` | `Date` | `RSSMRA85F10A562S` |
| <a id="tv-4"></a>TV-4 | `RSSMRA85T32A562S` | `Date` | `RSSMRA85T32A562S` |
| <a id="tv-5"></a>TV-5 | `1SSMRA85T10A562S` | `Structure` | `1SSMRA85T10A562S` |
| <a id="tv-6"></a>TV-6 | `RSSMRA85T10A562` | `Length` | `RSSMRA85T10A562` |
| <a id="tv-7"></a>TV-7 | `rssmra85t10a562s` | `Characters` | `rssmra85t10a562s` |
| <a id="tv-8"></a>TV-8 | `RSSMRA62B25E205I` | `Ok` | `RSSMRA62B25E205I` |
| <a id="tv-9"></a>TV-9 | `RSSMRA62B25E205Y` | `Checksum` | `RSSMRA62B25E205Y` |
| <a id="tv-10"></a>TV-10 | `RSSMRA85T50A562W` | `Ok` | `RSSMRA85T50A562W` |
| <a id="tv-11"></a>TV-11 | `RSSMRA85T10A56NH` | `Ok` | `RSSMRA85T10A56NH` |
| <a id="tv-12"></a>TV-12 | `RSSMRA85G10A562S` | `Date` | `RSSMRA85G10A562S` |
| <a id="tv-13"></a>TV-13 | `RSSMRA85B70A562S` | `Date` | `RSSMRA85B70A562S` |
| <a id="tv-14"></a>TV-14 | `RSSMRA85T101562S` | `Structure` | `RSSMRA85T101562S` |
| <a id="tv-15"></a>TV-15 | `§SSMRA85T10A562S` | `Characters` | `§SSMRA85T10A562S` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `RSSMRA85T10A562S` | `RSSMRA85T10A562S` |
