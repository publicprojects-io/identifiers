---
title: "Test vectors: Civil ID Number (Kuwait)"
identifier: al-kuwayt-al-raqm-al-madani
version: 0.1.1
status: accepted
---

# Test vectors: Civil ID Number (Kuwait)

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
| <a id="tv-1"></a>TV-1 | `290011501239` | `Ok` | `290011501239` |
| <a id="tv-2"></a>TV-2 | `29001150123` | `Length` | `29001150123` |
| <a id="tv-3"></a>TV-3 | `190011501239` | `Structure` | `190011501239` |
| <a id="tv-4"></a>TV-4 | `290013501239` | `Date` | `290013501239` |
| <a id="tv-5"></a>TV-5 | `290011501238` | `Checksum` | `290011501238` |
| <a id="tv-6"></a>TV-6 | `290011501247` | `Ok` | `290011501247` |
| <a id="tv-7"></a>TV-7 | `000000000027` | `Structure` | `000000000027` |
| <a id="tv-8"></a>TV-8 | `§90011501239` | `Characters` | `§90011501239` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `290011501239` | `290011501239` |
