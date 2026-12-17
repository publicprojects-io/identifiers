---
title: "Test vectors: Birth Number / 11-digit Personal ID (Norway)"
identifier: norge-fodselsnummer
version: 0.1.1
status: accepted
---

# Test vectors: Birth Number / 11-digit Personal ID (Norway)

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
| <a id="tv-1"></a>TV-1 | `01010750160` | `Ok` | `01010750160` |
| <a id="tv-2"></a>TV-2 | `0101851000` | `Length` | `0101851000` |
| <a id="tv-3"></a>TV-3 | `0101851000x` | `Characters` | `0101851000x` |
| <a id="tv-4"></a>TV-4 | `81010750160` | `Date` | `81010750160` |
| <a id="tv-5"></a>TV-5 | `11010750160` | `Checksum` | `11010750160` |
| <a id="tv-6"></a>TV-6 | `§1010750160` | `Characters` | `§1010750160` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `01010750160` | `01010750160` |
