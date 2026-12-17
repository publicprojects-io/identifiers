---
title: "Test vectors: Personal Numerical Code (CNP) (Romania)"
identifier: romania-cod-numeric-personal
version: 0.1.1
status: accepted
---

# Test vectors: Personal Numerical Code (CNP) (Romania)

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
| <a id="tv-1"></a>TV-1 | `1800101221144` | `Ok` | `1800101221144` |
| <a id="tv-2"></a>TV-2 | `1800101221145` | `Checksum` | `1800101221145` |
| <a id="tv-3"></a>TV-3 | `1800101991144` | `Structure` | `1800101991144` |
| <a id="tv-4"></a>TV-4 | `1800231221144` | `Date` | `1800231221144` |
| <a id="tv-5"></a>TV-5 | `180010122114` | `Length` | `180010122114` |
| <a id="tv-6"></a>TV-6 | `180010122114x` | `Characters` | `180010122114x` |
| <a id="tv-7"></a>TV-7 | `5000229510010` | `Ok` | `5000229510010` |
| <a id="tv-8"></a>TV-8 | `7990229010012` | `Ok` | `7990229010012` |
| <a id="tv-9"></a>TV-9 | `1800101010041` | `Ok` | `1800101010041` |
| <a id="tv-10"></a>TV-10 | `0800101221144` | `Structure` | `0800101221144` |
| <a id="tv-11"></a>TV-11 | `1800101471144` | `Structure` | `1800101471144` |
| <a id="tv-12"></a>TV-12 | `3000229010010` | `Date` | `3000229010010` |
| <a id="tv-13"></a>TV-13 | `§800101221144` | `Characters` | `§800101221144` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1800101221144` | `1800101221144` |
