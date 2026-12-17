---
title: "Test vectors: Personal Identity Number (Sweden)"
identifier: sverige-personnummer
version: 0.1.1
status: accepted
---

# Test vectors: Personal Identity Number (Sweden)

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
| <a id="tv-1"></a>TV-1 | `811218-9876` | `Ok` | `8112189876` |
| <a id="tv-2"></a>TV-2 | `811228-9874` | `Ok` | `8112289874` |
| <a id="tv-3"></a>TV-3 | `19811228-9874` | `Ok` | `198112289874` |
| <a id="tv-4"></a>TV-4 | `198112289874` | `Ok` | `198112289874` |
| <a id="tv-5"></a>TV-5 | `198102909874` | `Date` | `198102909874` |
| <a id="tv-6"></a>TV-6 | `811228-9875` | `Checksum` | `8112289875` |
| <a id="tv-7"></a>TV-7 | `19810230-9874` | `Date` | `198102309874` |
| <a id="tv-8"></a>TV-8 | `811228-987` | `Length` | `811228987` |
| <a id="tv-9"></a>TV-9 | `81122x-9874` | `Characters` | `81122x9874` |
| <a id="tv-10"></a>TV-10 | `811218+9876` | `Ok` | `8112189876` |
| <a id="tv-11"></a>TV-11 | `811278-9873` | `Ok` | `8112789873` |
| <a id="tv-12"></a>TV-12 | `20000229-2399` | `Ok` | `200002292399` |
| <a id="tv-13"></a>TV-13 | `19000229-2399` | `Date` | `190002292399` |
| <a id="tv-14"></a>TV-14 | `19811218-9877` | `Checksum` | `198112189877` |
| <a id="tv-15"></a>TV-15 | `§11218-9876` | `Characters` | `§112189876` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `811218-9876` | `8112189876` |
| <a id="cv-2"></a>CV-2 | `811228-9874` | `8112289874` |
| <a id="cv-3"></a>CV-3 | `19811228-9874` | `198112289874` |
| <a id="cv-4"></a>CV-4 | `811228-9875` | `8112289875` |
| <a id="cv-5"></a>CV-5 | `19810230-9874` | `198102309874` |
| <a id="cv-6"></a>CV-6 | `811228-987` | `811228987` |
| <a id="cv-7"></a>CV-7 | `81122x-9874` | `81122x9874` |
| <a id="cv-8"></a>CV-8 | `811218+9876` | `8112189876` |
| <a id="cv-9"></a>CV-9 | `811278-9873` | `8112789873` |
| <a id="cv-10"></a>CV-10 | `20000229-2399` | `200002292399` |
| <a id="cv-11"></a>CV-11 | `19000229-2399` | `190002292399` |
| <a id="cv-12"></a>CV-12 | `19811218-9877` | `198112189877` |
