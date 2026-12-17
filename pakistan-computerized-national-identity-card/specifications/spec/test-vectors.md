---
title: "Test vectors: Computerized National Identity Card Number (CNIC) (Pakistan)"
identifier: pakistan-computerized-national-identity-card
version: 0.1.0
status: accepted
---

# Test vectors: Computerized National Identity Card Number (CNIC) (Pakistan)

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
| <a id="tv-1"></a>TV-1 | `35202-1234567-1` | `Ok` | `3520212345671` |
| <a id="tv-2"></a>TV-2 | `352021234567` | `Length` | `352021234567` |
| <a id="tv-3"></a>TV-3 | `0520212345671` | `Structure` | `0520212345671` |
| <a id="tv-4"></a>TV-4 | `§5202-1234567-1` | `Characters` | `§520212345671` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `35202-1234567-1` | `3520212345671` |
