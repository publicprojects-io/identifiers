---
title: "Test vectors: National Identification Number (Thailand)"
identifier: prathet-thai-lek-prajam-tua-prachachon
version: 0.1.1
status: accepted
---

# Test vectors: National Identification Number (Thailand)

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
| <a id="tv-1"></a>TV-1 | `1-1017-00203-51-4` | `Ok` | `1101700203514` |
| <a id="tv-2"></a>TV-2 | `1-1017-00207-03-0` | `Ok` | `1101700207030` |
| <a id="tv-3"></a>TV-3 | `1-1017-00207-03` | `Length` | `110170020703` |
| <a id="tv-4"></a>TV-4 | `0101700203514` | `Checksum` | `0101700203514` |
| <a id="tv-5"></a>TV-5 | `§-1017-00203-51-4` | `Characters` | `§101700203514` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1-1017-00203-51-4` | `1101700203514` |
| <a id="cv-2"></a>CV-2 | `1-1017-00207-03-0` | `1101700207030` |
| <a id="cv-3"></a>CV-3 | `1-1017-00207-03` | `110170020703` |
