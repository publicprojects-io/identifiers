---
title: "Test vectors: National Passport Number (Romania)"
identifier: romania-pasaport
version: 0.1.0
status: accepted
---

# Test vectors: National Passport Number (Romania)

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
| <a id="tv-1"></a>TV-1 | `AB123456` | `Ok` | `AB123456` |
| <a id="tv-2"></a>TV-2 | `AB12345` | `Length` | `AB12345` |
| <a id="tv-3"></a>TV-3 | `0B123456` | `Structure` | `0B123456` |
| <a id="tv-4"></a>TV-4 | `§B123456` | `Characters` | `§B123456` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `AB123456` | `AB123456` |
