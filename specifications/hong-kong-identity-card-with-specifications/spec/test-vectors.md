---
title: "Test vectors: Hong Kong Identity Card Number (Hong Kong)"
identifier: hong-kong-identity-card
version: 0.1.0
status: accepted
---

# Test vectors: Hong Kong Identity Card Number (Hong Kong)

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
| <a id="tv-1"></a>TV-1 | `A123456(3)` | `Ok` | `A1234563` |
| <a id="tv-2"></a>TV-2 | `A1234563` | `Ok` | `A1234563` |
| <a id="tv-3"></a>TV-3 | `A123456(4)` | `Checksum` | `A1234564` |
| <a id="tv-4"></a>TV-4 | `123456AB(3)` | `Structure` | `123456AB3` |
| <a id="tv-5"></a>TV-5 | `A12345(3)` | `Length` | `A123453` |
| <a id="tv-6"></a>TV-6 | `a123456(3)` | `Characters` | `a1234563` |
| <a id="tv-7"></a>TV-7 | `AB123402(A)` | `Ok` | `AB123402A` |
| <a id="tv-8"></a>TV-8 | `A123404(0)` | `Ok` | `A1234040` |
| <a id="tv-9"></a>TV-9 | `ABC12345(6)` | `Structure` | `ABC123456` |
| <a id="tv-10"></a>TV-10 | `A123456(B)` | `Structure` | `A123456B` |
| <a id="tv-11"></a>TV-11 | `§123456(3)` | `Characters` | `§1234563` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `A123456(3)` | `A1234563` |
| <a id="cv-2"></a>CV-2 | `A123456(4)` | `A1234564` |
| <a id="cv-3"></a>CV-3 | `123456AB(3)` | `123456AB3` |
| <a id="cv-4"></a>CV-4 | `A12345(3)` | `A123453` |
| <a id="cv-5"></a>CV-5 | `a123456(3)` | `a1234563` |
| <a id="cv-6"></a>CV-6 | `AB123402(A)` | `AB123402A` |
| <a id="cv-7"></a>CV-7 | `A123404(0)` | `A1234040` |
| <a id="cv-8"></a>CV-8 | `ABC12345(6)` | `ABC123456` |
| <a id="cv-9"></a>CV-9 | `A123456(B)` | `A123456B` |
