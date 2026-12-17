---
title: "Test vectors: Resident Registration Number (RRN) (South Korea)"
identifier: hanguk-jumin-deungnok-beonho
version: 0.1.0
status: accepted
---

# Test vectors: Resident Registration Number (RRN) (South Korea)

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
| <a id="tv-1"></a>TV-1 | `800101-1234567` | `Ok` | `8001011234567` |
| <a id="tv-2"></a>TV-2 | `000229-3000000` | `Ok` | `0002293000000` |
| <a id="tv-3"></a>TV-3 | `000229-1000000` | `Date` | `0002291000000` |
| <a id="tv-4"></a>TV-4 | `800101123456` | `Length` | `800101123456` |
| <a id="tv-5"></a>TV-5 | `§00101-1234567` | `Characters` | `§001011234567` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `800101-1234567` | `8001011234567` |
| <a id="cv-2"></a>CV-2 | `000229-3000000` | `0002293000000` |
| <a id="cv-3"></a>CV-3 | `000229-1000000` | `0002291000000` |
