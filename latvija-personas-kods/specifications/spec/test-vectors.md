---
title: "Test vectors: Personal Code (Latvia)"
identifier: latvija-personas-kods
version: 0.1.1
status: accepted
---

# Test vectors: Personal Code (Latvia)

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
| <a id="tv-1"></a>TV-1 | `161175-19997` | `Ok` | `16117519997` |
| <a id="tv-2"></a>TV-2 | `32123456789` | `Ok` | `32123456789` |
| <a id="tv-3"></a>TV-3 | `161175-19998` | `Checksum` | `16117519998` |
| <a id="tv-4"></a>TV-4 | `311175-19997` | `Date` | `31117519997` |
| <a id="tv-5"></a>TV-5 | `161175-39997` | `Structure` | `16117539997` |
| <a id="tv-6"></a>TV-6 | `161175-1999` | `Length` | `1611751999` |
| <a id="tv-7"></a>TV-7 | `161175-1999x` | `Characters` | `1611751999x` |
| <a id="tv-8"></a>TV-8 | `32009999999` | `Ok` | `32009999999` |
| <a id="tv-9"></a>TV-9 | `290200-20017` | `Ok` | `29020020017` |
| <a id="tv-10"></a>TV-10 | `290200-00017` | `Date` | `29020000017` |
| <a id="tv-11"></a>TV-11 | `§61175-19997` | `Characters` | `§6117519997` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `161175-19997` | `16117519997` |
| <a id="cv-2"></a>CV-2 | `161175-19998` | `16117519998` |
| <a id="cv-3"></a>CV-3 | `311175-19997` | `31117519997` |
| <a id="cv-4"></a>CV-4 | `161175-39997` | `16117539997` |
| <a id="cv-5"></a>CV-5 | `161175-1999` | `1611751999` |
| <a id="cv-6"></a>CV-6 | `161175-1999x` | `1611751999x` |
| <a id="cv-7"></a>CV-7 | `290200-20017` | `29020020017` |
| <a id="cv-8"></a>CV-8 | `290200-00017` | `29020000017` |
