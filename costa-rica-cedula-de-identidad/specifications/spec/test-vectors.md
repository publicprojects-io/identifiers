---
title: "Test vectors: Identity Card Number (Costa Rica)"
identifier: costa-rica-cedula-de-identidad
version: 0.1.0
status: accepted
---

# Test vectors: Identity Card Number (Costa Rica)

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
| <a id="tv-1"></a>TV-1 | `1-0613-0584` | `Ok` | `106130584` |
| <a id="tv-2"></a>TV-2 | `1-613-584` | `Ok` | `106130584` |
| <a id="tv-3"></a>TV-3 | `0106130584` | `Ok` | `0106130584` |
| <a id="tv-4"></a>TV-4 | `0006130584` | `Structure` | `0006130584` |
| <a id="tv-5"></a>TV-5 | `10613058` | `Length` | `10613058` |
| <a id="tv-6"></a>TV-6 | `§-0613-0584` | `Characters` | `§06130584` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1-0613-0584` | `106130584` |
| <a id="cv-2"></a>CV-2 | `1-613-584` | `106130584` |
