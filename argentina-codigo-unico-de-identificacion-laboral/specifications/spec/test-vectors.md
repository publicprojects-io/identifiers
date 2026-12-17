---
title: "Test vectors: Unique Labour Identification Code (CUIL) (Argentina)"
identifier: argentina-codigo-unico-de-identificacion-laboral
version: 0.1.1
status: accepted
---

# Test vectors: Unique Labour Identification Code (CUIL) (Argentina)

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
| <a id="tv-1"></a>TV-1 | `20-12345678-6` | `Ok` | `20123456786` |
| <a id="tv-2"></a>TV-2 | `2012345678` | `Length` | `2012345678` |
| <a id="tv-3"></a>TV-3 | `00123456786` | `Structure` | `00123456786` |
| <a id="tv-4"></a>TV-4 | `30123456786` | `Checksum` | `30123456786` |
| <a id="tv-5"></a>TV-5 | `§0-12345678-6` | `Characters` | `§0123456786` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `20-12345678-6` | `20123456786` |
