---
title: "Test vectors: National Code (Iran)"
identifier: iran-kod-e-melli
version: 0.1.0
status: accepted
---

# Test vectors: National Code (Iran)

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
| <a id="tv-1"></a>TV-1 | `0499370899` | `Ok` | `0499370899` |
| <a id="tv-2"></a>TV-2 | `0499370898` | `Checksum` | `0499370898` |
| <a id="tv-3"></a>TV-3 | `1111111111` | `Structure` | `1111111111` |
| <a id="tv-4"></a>TV-4 | `049937089` | `Length` | `049937089` |
| <a id="tv-5"></a>TV-5 | `049937089x` | `Characters` | `049937089x` |
| <a id="tv-6"></a>TV-6 | `0499370090` | `Ok` | `0499370090` |
| <a id="tv-7"></a>TV-7 | `0499370041` | `Ok` | `0499370041` |
| <a id="tv-8"></a>TV-8 | `0499370890` | `Checksum` | `0499370890` |
| <a id="tv-9"></a>TV-9 | `§499370899` | `Characters` | `§499370899` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `0499370899` | `0499370899` |
