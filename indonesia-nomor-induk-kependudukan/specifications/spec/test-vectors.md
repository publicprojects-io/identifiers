---
title: "Test vectors: Population Identification Number (NIK) (Indonesia)"
identifier: indonesia-nomor-induk-kependudukan
version: 0.1.0
status: accepted
---

# Test vectors: Population Identification Number (NIK) (Indonesia)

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
| <a id="tv-1"></a>TV-1 | `3171 0145 0180 0001` | `Ok` | `3171014501800001` |
| <a id="tv-2"></a>TV-2 | `3171010110800001` | `Ok` | `3171010110800001` |
| <a id="tv-3"></a>TV-3 | `3171015110800001` | `Ok` | `3171015110800001` |
| <a id="tv-4"></a>TV-4 | `3171013110800001` | `Ok` | `3171013110800001` |
| <a id="tv-5"></a>TV-5 | `3171011113800001` | `Date` | `3171011113800001` |
| <a id="tv-6"></a>TV-6 | `317101011080000` | `Length` | `317101011080000` |
| <a id="tv-7"></a>TV-7 | `0071014501800001` | `Structure` | `0071014501800001` |
| <a id="tv-8"></a>TV-8 | `§171 0145 0180 0001` | `Characters` | `§171014501800001` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `3171 0145 0180 0001` | `3171014501800001` |
