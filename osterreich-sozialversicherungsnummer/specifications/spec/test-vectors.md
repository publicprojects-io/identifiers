---
title: "Test vectors: Social Insurance Number (SVNR) (Austria)"
identifier: osterreich-sozialversicherungsnummer
version: 0.1.1
status: accepted
---

# Test vectors: Social Insurance Number (SVNR) (Austria)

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
| <a id="tv-1"></a>TV-1 | `1237 010180` | `Ok` | `1237010180` |
| <a id="tv-2"></a>TV-2 | `1238 010180` | `Checksum` | `1238010180` |
| <a id="tv-3"></a>TV-3 | `1237 320180` | `Date` | `1237320180` |
| <a id="tv-4"></a>TV-4 | `1237 01018` | `Length` | `123701018` |
| <a id="tv-5"></a>TV-5 | `0237010180` | `Structure` | `0237010180` |
| <a id="tv-6"></a>TV-6 | `§237 010180` | `Characters` | `§237010180` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1237 010180` | `1237010180` |
| <a id="cv-2"></a>CV-2 | `1238 010180` | `1238010180` |
| <a id="cv-3"></a>CV-3 | `1237 320180` | `1237320180` |
| <a id="cv-4"></a>CV-4 | `1237 01018` | `123701018` |
