---
title: "Test vectors: Citizen Service Number (BSN) (Netherlands)"
identifier: nederland-burgerservice-nummer
version: 0.1.1
status: accepted
---

# Test vectors: Citizen Service Number (BSN) (Netherlands)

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
| <a id="tv-1"></a>TV-1 | `111222333` | `Ok` | `111222333` |
| <a id="tv-2"></a>TV-2 | `111222334` | `Checksum` | `111222334` |
| <a id="tv-3"></a>TV-3 | `000000000` | `Checksum` | `000000000` |
| <a id="tv-4"></a>TV-4 | `11122233` | `Length` | `11122233` |
| <a id="tv-5"></a>TV-5 | `11122233a` | `Characters` | `11122233a` |
| <a id="tv-6"></a>TV-6 | `§11222333` | `Characters` | `§11222333` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `111222333` | `111222333` |
