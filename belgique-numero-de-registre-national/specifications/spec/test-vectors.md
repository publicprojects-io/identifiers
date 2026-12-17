---
title: "Test vectors: National Register Number (NRN) (Belgium)"
identifier: belgique-numero-de-registre-national
version: 0.1.1
status: accepted
---

# Test vectors: National Register Number (NRN) (Belgium)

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
| <a id="tv-1"></a>TV-1 | `85.07.30-033.28` | `Ok` | `85073003328` |
| <a id="tv-2"></a>TV-2 | `85.07.30-033.29` | `Checksum` | `85073003329` |
| <a id="tv-3"></a>TV-3 | `85.19.30-033.28` | `Date` | `85193003328` |
| <a id="tv-4"></a>TV-4 | `85.07.32-033.28` | `Date` | `85073203328` |
| <a id="tv-5"></a>TV-5 | `85.07.30-000.28` | `Structure` | `85073000028` |
| <a id="tv-6"></a>TV-6 | `85.07.30-033.2` | `Length` | `8507300332` |
| <a id="tv-7"></a>TV-7 | `85.07.30-033.2x` | `Characters` | `8507300332x` |
| <a id="tv-8"></a>TV-8 | `20.01.01-001.37` | `Ok` | `20010100137` |
| <a id="tv-9"></a>TV-9 | `00.01.01-001.05` | `Ok` | `00010100105` |
| <a id="tv-10"></a>TV-10 | `85.27.30-033.71` | `Ok` | `85273003371` |
| <a id="tv-11"></a>TV-11 | `85.47.30-033.17` | `Ok` | `85473003317` |
| <a id="tv-12"></a>TV-12 | `85.00.00-001.38` | `Ok` | `85000000138` |
| <a id="tv-13"></a>TV-13 | `85.13.01-001.00` | `Date` | `85130100100` |
| <a id="tv-14"></a>TV-14 | `85.07.30-000.61` | `Structure` | `85073000061` |
| <a id="tv-15"></a>TV-15 | `§5.07.30-033.28` | `Characters` | `§5073003328` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `85.07.30-033.28` | `85073003328` |
| <a id="cv-2"></a>CV-2 | `85.07.30-033.29` | `85073003329` |
| <a id="cv-3"></a>CV-3 | `85.19.30-033.28` | `85193003328` |
| <a id="cv-4"></a>CV-4 | `85.07.32-033.28` | `85073203328` |
| <a id="cv-5"></a>CV-5 | `85.07.30-000.28` | `85073000028` |
| <a id="cv-6"></a>CV-6 | `85.07.30-033.2` | `8507300332` |
| <a id="cv-7"></a>CV-7 | `85.07.30-033.2x` | `8507300332x` |
| <a id="cv-8"></a>CV-8 | `20.01.01-001.37` | `20010100137` |
| <a id="cv-9"></a>CV-9 | `00.01.01-001.05` | `00010100105` |
| <a id="cv-10"></a>CV-10 | `85.27.30-033.71` | `85273003371` |
| <a id="cv-11"></a>CV-11 | `85.47.30-033.17` | `85473003317` |
| <a id="cv-12"></a>CV-12 | `85.00.00-001.38` | `85000000138` |
| <a id="cv-13"></a>CV-13 | `85.13.01-001.00` | `85130100100` |
| <a id="cv-14"></a>CV-14 | `85.07.30-000.61` | `85073000061` |
