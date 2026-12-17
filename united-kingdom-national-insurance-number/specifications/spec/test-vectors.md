---
title: "Test vectors: National Insurance Number (NINO) (United Kingdom)"
identifier: united-kingdom-national-insurance-number
version: 0.1.1
status: accepted
---

# Test vectors: National Insurance Number (NINO) (United Kingdom)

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
| <a id="tv-1"></a>TV-1 | `AB 12 34 56 C` | `Ok` | `AB123456C` |
| <a id="tv-2"></a>TV-2 | `JG103759A` | `Ok` | `JG103759A` |
| <a id="tv-3"></a>TV-3 | `DA123456C` | `Structure` | `DA123456C` |
| <a id="tv-4"></a>TV-4 | `AO123456C` | `Structure` | `AO123456C` |
| <a id="tv-5"></a>TV-5 | `BG123456C` | `Structure` | `BG123456C` |
| <a id="tv-6"></a>TV-6 | `ZZ123456C` | `Structure` | `ZZ123456C` |
| <a id="tv-7"></a>TV-7 | `AB123456E` | `Structure` | `AB123456E` |
| <a id="tv-8"></a>TV-8 | `AB12345C` | `Length` | `AB12345C` |
| <a id="tv-9"></a>TV-9 | `AB123456A` | `Ok` | `AB123456A` |
| <a id="tv-10"></a>TV-10 | `§B 12 34 56 C` | `Characters` | `§B123456C` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `AB 12 34 56 C` | `AB123456C` |
