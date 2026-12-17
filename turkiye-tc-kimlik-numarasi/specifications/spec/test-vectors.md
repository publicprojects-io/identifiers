---
title: "Test vectors: Turkish Republic Identity Number (Turkey)"
identifier: turkiye-tc-kimlik-numarasi
version: 0.1.1
status: accepted
---

# Test vectors: Turkish Republic Identity Number (Turkey)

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
| <a id="tv-1"></a>TV-1 | `10000000146` | `Ok` | `10000000146` |
| <a id="tv-2"></a>TV-2 | `1234567890` | `Length` | `1234567890` |
| <a id="tv-3"></a>TV-3 | `1234567890x` | `Characters` | `1234567890x` |
| <a id="tv-4"></a>TV-4 | `00000000146` | `Structure` | `00000000146` |
| <a id="tv-5"></a>TV-5 | `20000000146` | `Checksum` | `20000000146` |
| <a id="tv-6"></a>TV-6 | `§0000000146` | `Characters` | `§0000000146` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `10000000146` | `10000000146` |
