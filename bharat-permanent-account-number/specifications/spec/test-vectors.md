---
title: "Test vectors: Permanent Account Number (PAN) (India)"
identifier: bharat-permanent-account-number
version: 0.1.1
status: accepted
---

# Test vectors: Permanent Account Number (PAN) (India)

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
| <a id="tv-1"></a>TV-1 | `ABCPE1234F` | `Ok` | `ABCPE1234F` |
| <a id="tv-2"></a>TV-2 | `ABCPE1234` | `Length` | `ABCPE1234` |
| <a id="tv-3"></a>TV-3 | `ABCPE12345` | `Structure` | `ABCPE12345` |
| <a id="tv-4"></a>TV-4 | `ABCXE1234F` | `Structure` | `ABCXE1234F` |
| <a id="tv-5"></a>TV-5 | `ABCPE0000F` | `Structure` | `ABCPE0000F` |
| <a id="tv-6"></a>TV-6 | `ABCCE1234F` | `Ok` | `ABCCE1234F` |
| <a id="tv-7"></a>TV-7 | `§BCPE1234F` | `Characters` | `§BCPE1234F` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `ABCPE1234F` | `ABCPE1234F` |
