---
title: "Test vectors: Aadhaar (India)"
identifier: bharat-aadhaar
version: 0.1.0
status: accepted
---

# Test vectors: Aadhaar (India)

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
| <a id="tv-1"></a>TV-1 | `2341 2341 2346` | `Ok` | `234123412346` |
| <a id="tv-2"></a>TV-2 | `2345678901` | `Length` | `2345678901` |
| <a id="tv-3"></a>TV-3 | `23456789012x` | `Characters` | `23456789012x` |
| <a id="tv-4"></a>TV-4 | `1341 2341 2346` | `Structure` | `134123412346` |
| <a id="tv-5"></a>TV-5 | `2341 2341 2345` | `Checksum` | `234123412345` |
| <a id="tv-6"></a>TV-6 | `§341 2341 2346` | `Characters` | `§34123412346` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `2341 2341 2346` | `234123412346` |
| <a id="cv-2"></a>CV-2 | `1341 2341 2346` | `134123412346` |
| <a id="cv-3"></a>CV-3 | `2341 2341 2345` | `234123412345` |
