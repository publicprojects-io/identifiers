---
title: "Test vectors: National Health Service (NHS) Number (United Kingdom)"
identifier: united-kingdom-national-health-service-number
version: 0.1.0
status: accepted
---

# Test vectors: National Health Service (NHS) Number (United Kingdom)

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
| <a id="tv-1"></a>TV-1 | `943 476 5919` | `Ok` | `9434765919` |
| <a id="tv-2"></a>TV-2 | `9434765919` | `Ok` | `9434765919` |
| <a id="tv-3"></a>TV-3 | `943 476 5900` | `Ok` | `9434765900` |
| <a id="tv-4"></a>TV-4 | `999 999 9999` | `Ok` | `9999999999` |
| <a id="tv-5"></a>TV-5 | `943 476 5918` | `Checksum` | `9434765918` |
| <a id="tv-6"></a>TV-6 | `943 476 5960` | `Checksum` | `9434765960` |
| <a id="tv-7"></a>TV-7 | `943 476 591` | `Length` | `943476591` |
| <a id="tv-8"></a>TV-8 | `943 476 59190` | `Length` | `94347659190` |
| <a id="tv-9"></a>TV-9 | `943 476 591X` | `Characters` | `943476591X` |
| <a id="tv-10"></a>TV-10 | (empty string) | `Characters` | (empty string) |
| <a id="tv-11"></a>TV-11 | `9434765080` | `Ok` | `9434765080` |
| <a id="tv-12"></a>TV-12 | `9434765030` | `Checksum` | `9434765030` |
| <a id="tv-13"></a>TV-13 | `9434765918` | `Checksum` | `9434765918` |
| <a id="tv-14"></a>TV-14 | `§43 476 5919` | `Characters` | `§434765919` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `943 476 5919` | `9434765919` |
| <a id="cv-2"></a>CV-2 | `943 476 5900` | `9434765900` |
| <a id="cv-3"></a>CV-3 | `999 999 9999` | `9999999999` |
| <a id="cv-4"></a>CV-4 | `943 476 5918` | `9434765918` |
| <a id="cv-5"></a>CV-5 | `943 476 5960` | `9434765960` |
| <a id="cv-6"></a>CV-6 | `943 476 591` | `943476591` |
| <a id="cv-7"></a>CV-7 | `943 476 59190` | `94347659190` |
| <a id="cv-8"></a>CV-8 | `943 476 591X` | `943476591X` |
