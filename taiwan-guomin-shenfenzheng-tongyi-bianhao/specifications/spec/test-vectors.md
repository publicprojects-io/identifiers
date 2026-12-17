---
title: "Test vectors: National Identification Card Number (Taiwan)"
identifier: taiwan-guomin-shenfenzheng-tongyi-bianhao
version: 0.1.0
status: accepted
---

# Test vectors: National Identification Card Number (Taiwan)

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
| <a id="tv-1"></a>TV-1 | `A123456789` | `Ok` | `A123456789` |
| <a id="tv-2"></a>TV-2 | `A12345678` | `Length` | `A12345678` |
| <a id="tv-3"></a>TV-3 | `0123456789` | `Structure` | `0123456789` |
| <a id="tv-4"></a>TV-4 | `B123456789` | `Checksum` | `B123456789` |
| <a id="tv-5"></a>TV-5 | `§123456789` | `Characters` | `§123456789` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `A123456789` | `A123456789` |
