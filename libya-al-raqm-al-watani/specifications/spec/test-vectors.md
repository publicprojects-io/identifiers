---
title: "Test vectors: National Number (Libya)"
identifier: libya-al-raqm-al-watani
version: 0.1.1
status: accepted
---

# Test vectors: National Number (Libya)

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
| <a id="tv-1"></a>TV-1 | `119800012345` | `Ok` | `119800012345` |
| <a id="tv-2"></a>TV-2 | `11980001234` | `Length` | `11980001234` |
| <a id="tv-3"></a>TV-3 | `319800012345` | `Structure` | `319800012345` |
| <a id="tv-4"></a>TV-4 | `118800012345` | `Structure` | `118800012345` |
| <a id="tv-5"></a>TV-5 | `220050012345` | `Ok` | `220050012345` |
| <a id="tv-6"></a>TV-6 | `§19800012345` | `Characters` | `§19800012345` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `119800012345` | `119800012345` |
