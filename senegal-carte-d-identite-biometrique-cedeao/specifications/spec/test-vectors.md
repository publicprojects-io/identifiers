---
title: "Test vectors: ECOWAS Biometric Identity Card Number (Senegal)"
identifier: senegal-carte-d-identite-biometrique-cedeao
version: 0.1.1
status: accepted
---

# Test vectors: ECOWAS Biometric Identity Card Number (Senegal)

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
| <a id="tv-1"></a>TV-1 | `1 01 19800115 12345 6` | `Ok` | `10119800115123456` |
| <a id="tv-2"></a>TV-2 | `1011980011512345` | `Length` | `1011980011512345` |
| <a id="tv-3"></a>TV-3 | `30119800115123456` | `Structure` | `30119800115123456` |
| <a id="tv-4"></a>TV-4 | `10119800230123456` | `Date` | `10119800230123456` |
| <a id="tv-5"></a>TV-5 | `21420000229000011` | `Ok` | `21420000229000011` |
| <a id="tv-6"></a>TV-6 | `§ 01 19800115 12345 6` | `Characters` | `§0119800115123456` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1 01 19800115 12345 6` | `10119800115123456` |
