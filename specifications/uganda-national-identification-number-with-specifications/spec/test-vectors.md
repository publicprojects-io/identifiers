---
title: "Test vectors: National Identification Number (NIN) (Uganda)"
identifier: uganda-national-identification-number
version: 0.1.0
status: accepted
---

# Test vectors: National Identification Number (NIN) (Uganda)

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
| <a id="tv-1"></a>TV-1 | `CM90123456ABCD` | `Ok` | `CM90123456ABCD` |
| <a id="tv-2"></a>TV-2 | `CM90123456ABC` | `Length` | `CM90123456ABC` |
| <a id="tv-3"></a>TV-3 | `C190123456ABCD` | `Structure` | `C190123456ABCD` |
| <a id="tv-4"></a>TV-4 | `CM9012345AABCD` | `Structure` | `CM9012345AABCD` |
| <a id="tv-5"></a>TV-5 | `CF85012345678X` | `Ok` | `CF85012345678X` |
| <a id="tv-6"></a>TV-6 | `§M90123456ABCD` | `Characters` | `§M90123456ABCD` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `CM90123456ABCD` | `CM90123456ABCD` |
