---
title: "Test vectors: Community Health Index (CHI) Number (Scotland)"
identifier: alba-community-health-index
version: 0.1.1
status: accepted
---

# Test vectors: Community Health Index (CHI) Number (Scotland)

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
| <a id="tv-1"></a>TV-1 | `010180 1238` | `Ok` | `0101801238` |
| <a id="tv-2"></a>TV-2 | `0101801239` | `Checksum` | `0101801239` |
| <a id="tv-3"></a>TV-3 | `3201801238` | `Date` | `3201801238` |
| <a id="tv-4"></a>TV-4 | `010101001` | `Length` | `010101001` |
| <a id="tv-5"></a>TV-5 | `§10180 1238` | `Characters` | `§101801238` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `010180 1238` | `0101801238` |
