---
title: "Test vectors: MyKad Number (NRIC) (Malaysia)"
identifier: malaysia-kad-pengenalan
version: 0.1.1
status: accepted
---

# Test vectors: MyKad Number (NRIC) (Malaysia)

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
| <a id="tv-1"></a>TV-1 | `800101-14-5678` | `Ok` | `800101145678` |
| <a id="tv-2"></a>TV-2 | `801301-14-5678` | `Date` | `801301145678` |
| <a id="tv-3"></a>TV-3 | `800431-14-5678` | `Date` | `800431145678` |
| <a id="tv-4"></a>TV-4 | `800101-14-567` | `Length` | `80010114567` |
| <a id="tv-5"></a>TV-5 | `800101-14-567x` | `Characters` | `80010114567x` |
| <a id="tv-6"></a>TV-6 | `990229-14-5678` | `Ok` | `990229145678` |
| <a id="tv-7"></a>TV-7 | `800230-14-5678` | `Date` | `800230145678` |
| <a id="tv-8"></a>TV-8 | `§00101-14-5678` | `Characters` | `§00101145678` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `800101-14-5678` | `800101145678` |
| <a id="cv-2"></a>CV-2 | `801301-14-5678` | `801301145678` |
| <a id="cv-3"></a>CV-3 | `800431-14-5678` | `800431145678` |
| <a id="cv-4"></a>CV-4 | `800101-14-567` | `80010114567` |
| <a id="cv-5"></a>CV-5 | `800101-14-567x` | `80010114567x` |
| <a id="cv-6"></a>CV-6 | `990229-14-5678` | `990229145678` |
| <a id="cv-7"></a>CV-7 | `800230-14-5678` | `800230145678` |
