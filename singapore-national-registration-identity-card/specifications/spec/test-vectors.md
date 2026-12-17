---
title: "Test vectors: National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore)"
identifier: singapore-national-registration-identity-card
version: 0.1.1
status: accepted
---

# Test vectors: National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore)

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
| <a id="tv-1"></a>TV-1 | `S1234567D` | `Ok` | `S1234567D` |
| <a id="tv-2"></a>TV-2 | `T1234567J` | `Ok` | `T1234567J` |
| <a id="tv-3"></a>TV-3 | `F1234567N` | `Ok` | `F1234567N` |
| <a id="tv-4"></a>TV-4 | `G1234567X` | `Ok` | `G1234567X` |
| <a id="tv-5"></a>TV-5 | `S1234567` | `Length` | `S1234567` |
| <a id="tv-6"></a>TV-6 | `01234567D` | `Structure` | `01234567D` |
| <a id="tv-7"></a>TV-7 | `F1234567D` | `Checksum` | `F1234567D` |
| <a id="tv-8"></a>TV-8 | `§1234567D` | `Characters` | `§1234567D` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `S1234567D` | `S1234567D` |
