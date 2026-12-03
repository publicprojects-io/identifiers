---
title: "Test vectors: Social Security Number (SSN) (United States)"
identifier: united-states-social-security-number
version: 0.1.0
status: accepted
---

# Test vectors: Social Security Number (SSN) (United States)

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
| <a id="tv-1"></a>TV-1 | `123-45-6789` | `Ok` | `123456789` |
| <a id="tv-2"></a>TV-2 | `899-99-9999` | `Ok` | `899999999` |
| <a id="tv-3"></a>TV-3 | `000-12-3456` | `Structure` | `000123456` |
| <a id="tv-4"></a>TV-4 | `666-12-3456` | `Structure` | `666123456` |
| <a id="tv-5"></a>TV-5 | `900-12-3456` | `Structure` | `900123456` |
| <a id="tv-6"></a>TV-6 | `123-00-6789` | `Structure` | `123006789` |
| <a id="tv-7"></a>TV-7 | `123-45-0000` | `Structure` | `123450000` |
| <a id="tv-8"></a>TV-8 | `123-45-678` | `Length` | `12345678` |
| <a id="tv-9"></a>TV-9 | `123-45-678x` | `Characters` | `12345678x` |
| <a id="tv-10"></a>TV-10 | `000-45-6789` | `Structure` | `000456789` |
| <a id="tv-11"></a>TV-11 | `666-45-6789` | `Structure` | `666456789` |
| <a id="tv-12"></a>TV-12 | `900-45-6789` | `Structure` | `900456789` |
| <a id="tv-13"></a>TV-13 | `§23-45-6789` | `Characters` | `§23456789` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `123-45-6789` | `123456789` |
| <a id="cv-2"></a>CV-2 | `899-99-9999` | `899999999` |
| <a id="cv-3"></a>CV-3 | `000-12-3456` | `000123456` |
| <a id="cv-4"></a>CV-4 | `666-12-3456` | `666123456` |
| <a id="cv-5"></a>CV-5 | `900-12-3456` | `900123456` |
| <a id="cv-6"></a>CV-6 | `123-00-6789` | `123006789` |
| <a id="cv-7"></a>CV-7 | `123-45-0000` | `123450000` |
| <a id="cv-8"></a>CV-8 | `123-45-678` | `12345678` |
| <a id="cv-9"></a>CV-9 | `123-45-678x` | `12345678x` |
| <a id="cv-10"></a>CV-10 | `000-45-6789` | `000456789` |
| <a id="cv-11"></a>CV-11 | `666-45-6789` | `666456789` |
| <a id="cv-12"></a>CV-12 | `900-45-6789` | `900456789` |
