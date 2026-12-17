---
title: "Test vectors: South African Identity Number (South Africa)"
identifier: south-africa-identity-number
version: 0.1.0
status: accepted
---

# Test vectors: South African Identity Number (South Africa)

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
| <a id="tv-1"></a>TV-1 | `8001015009087` | `Ok` | `8001015009087` |
| <a id="tv-2"></a>TV-2 | `8001015009086` | `Checksum` | `8001015009086` |
| <a id="tv-3"></a>TV-3 | `8013015009087` | `Date` | `8013015009087` |
| <a id="tv-4"></a>TV-4 | `800101500908` | `Length` | `800101500908` |
| <a id="tv-5"></a>TV-5 | `800101500908x` | `Characters` | `800101500908x` |
| <a id="tv-6"></a>TV-6 | `8001015009287` | `Structure` | `8001015009287` |
| <a id="tv-7"></a>TV-7 | `§001015009087` | `Characters` | `§001015009087` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `8001015009087` | `8001015009087` |
