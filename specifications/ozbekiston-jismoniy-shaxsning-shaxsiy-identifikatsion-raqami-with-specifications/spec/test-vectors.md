---
title: "Test vectors: Personal Identification Number of an Individual (PINFL) (Uzbekistan)"
identifier: ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
version: 0.1.0
status: accepted
---

# Test vectors: Personal Identification Number of an Individual (PINFL) (Uzbekistan)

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
| <a id="tv-1"></a>TV-1 | `31234567890123` | `Ok` | `31234567890123` |
| <a id="tv-2"></a>TV-2 | `3123456789012` | `Length` | `3123456789012` |
| <a id="tv-3"></a>TV-3 | `01234567890123` | `Structure` | `01234567890123` |
| <a id="tv-4"></a>TV-4 | `§1234567890123` | `Characters` | `§1234567890123` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `31234567890123` | `31234567890123` |
