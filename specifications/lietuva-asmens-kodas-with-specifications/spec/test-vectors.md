---
title: "Test vectors: Personal Code (Lithuania)"
identifier: lietuva-asmens-kodas
version: 0.1.0
status: accepted
---

# Test vectors: Personal Code (Lithuania)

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
| <a id="tv-1"></a>TV-1 | `33309240064` | `Ok` | `33309240064` |
| <a id="tv-2"></a>TV-2 | `39001010841` | `Ok` | `39001010841` |
| <a id="tv-3"></a>TV-3 | `39001010590` | `Ok` | `39001010590` |
| <a id="tv-4"></a>TV-4 | `3900101000` | `Length` | `3900101000` |
| <a id="tv-5"></a>TV-5 | `3900101000x` | `Characters` | `3900101000x` |
| <a id="tv-6"></a>TV-6 | `03309240064` | `Structure` | `03309240064` |
| <a id="tv-7"></a>TV-7 | `33319240064` | `Date` | `33319240064` |
| <a id="tv-8"></a>TV-8 | `13309240064` | `Checksum` | `13309240064` |
| <a id="tv-9"></a>TV-9 | `§3309240064` | `Characters` | `§3309240064` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `33309240064` | `33309240064` |
