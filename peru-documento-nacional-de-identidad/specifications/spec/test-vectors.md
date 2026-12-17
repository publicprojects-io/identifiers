---
title: "Test vectors: National Identity Document (DNI) (Peru)"
identifier: peru-documento-nacional-de-identidad
version: 0.1.1
status: accepted
---

# Test vectors: National Identity Document (DNI) (Peru)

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
| <a id="tv-1"></a>TV-1 | `10117410-2` | `Ok` | `101174102` |
| <a id="tv-2"></a>TV-2 | `10117410` | `Ok` | `10117410` |
| <a id="tv-3"></a>TV-3 | `10117410-G` | `Ok` | `10117410G` |
| <a id="tv-4"></a>TV-4 | `10117410-3` | `Checksum` | `101174103` |
| <a id="tv-5"></a>TV-5 | `1011741020` | `Length` | `1011741020` |
| <a id="tv-6"></a>TV-6 | `§0117410-2` | `Characters` | `§01174102` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `10117410-2` | `101174102` |
| <a id="cv-2"></a>CV-2 | `10117410-G` | `10117410G` |
| <a id="cv-3"></a>CV-3 | `10117410-3` | `101174103` |
