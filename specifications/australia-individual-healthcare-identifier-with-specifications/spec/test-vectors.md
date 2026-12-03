---
title: "Test vectors: Individual Healthcare Identifier (IHI) (Australia)"
identifier: australia-individual-healthcare-identifier
version: 0.1.0
status: accepted
---

# Test vectors: Individual Healthcare Identifier (IHI) (Australia)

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
| <a id="tv-1"></a>TV-1 | `8003 6087 6543 2109` | `Ok` | `8003608765432109` |
| <a id="tv-2"></a>TV-2 | `800360876543210` | `Length` | `800360876543210` |
| <a id="tv-3"></a>TV-3 | `0003608765432109` | `Structure` | `0003608765432109` |
| <a id="tv-4"></a>TV-4 | `8003600765432109` | `Checksum` | `8003600765432109` |
| <a id="tv-5"></a>TV-5 | `§003 6087 6543 2109` | `Characters` | `§003608765432109` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `8003 6087 6543 2109` | `8003608765432109` |
