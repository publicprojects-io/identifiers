---
title: "Test vectors: Qatar ID Number (QID) (Qatar)"
identifier: qatar-al-raqm-al-shakhsi
version: 0.1.1
status: accepted
---

# Test vectors: Qatar ID Number (QID) (Qatar)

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
| <a id="tv-1"></a>TV-1 | `28563412345` | `Ok` | `28563412345` |
| <a id="tv-2"></a>TV-2 | `2856341234` | `Length` | `2856341234` |
| <a id="tv-3"></a>TV-3 | `18563412345` | `Structure` | `18563412345` |
| <a id="tv-4"></a>TV-4 | `§8563412345` | `Characters` | `§8563412345` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `28563412345` | `28563412345` |
