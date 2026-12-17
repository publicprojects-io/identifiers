---
title: "Test vectors: Personal Identification Number (PIN) (Kyrgyzstan)"
identifier: kyrgyzstan-zheke-identifikatsiyalyk-nomer
version: 0.1.1
status: accepted
---

# Test vectors: Personal Identification Number (PIN) (Kyrgyzstan)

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
| <a id="tv-1"></a>TV-1 | `21501199010012` | `Ok` | `21501199010012` |
| <a id="tv-2"></a>TV-2 | `2150119901001` | `Length` | `2150119901001` |
| <a id="tv-3"></a>TV-3 | `01501199010012` | `Structure` | `01501199010012` |
| <a id="tv-4"></a>TV-4 | `23002199010012` | `Date` | `23002199010012` |
| <a id="tv-5"></a>TV-5 | `12902200050011` | `Ok` | `12902200050011` |
| <a id="tv-6"></a>TV-6 | `§1501199010012` | `Characters` | `§1501199010012` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `21501199010012` | `21501199010012` |
