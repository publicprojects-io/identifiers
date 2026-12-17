---
title: "Test vectors: National Identity Card Number (Liechtenstein)"
identifier: liechtenstein-national-identity-card-number
version: 0.1.1
status: accepted
---

# Test vectors: National Identity Card Number (Liechtenstein)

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
| <a id="tv-1"></a>TV-1 | `ID022143586` | `Ok` | `ID022143586` |
| <a id="tv-2"></a>TV-2 | `ID0221435860` | `Length` | `ID0221435860` |
| <a id="tv-3"></a>TV-3 | `0D022143586` | `Structure` | `0D022143586` |
| <a id="tv-4"></a>TV-4 | `§D022143586` | `Characters` | `§D022143586` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `ID022143586` | `ID022143586` |
