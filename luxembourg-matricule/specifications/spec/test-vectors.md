---
title: "Test vectors: National Identification Number (Matricule) (Luxembourg)"
identifier: luxembourg-matricule
version: 0.1.0
status: accepted
---

# Test vectors: National Identification Number (Matricule) (Luxembourg)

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
| <a id="tv-1"></a>TV-1 | `1893 1201 05732` | `Ok` | `1893120105732` |
| <a id="tv-2"></a>TV-2 | `1893120105742` | `Checksum` | `1893120105742` |
| <a id="tv-3"></a>TV-3 | `1893120105733` | `Checksum` | `1893120105733` |
| <a id="tv-4"></a>TV-4 | `1893130105732` | `Date` | `1893130105732` |
| <a id="tv-5"></a>TV-5 | `189312010573` | `Length` | `189312010573` |
| <a id="tv-6"></a>TV-6 | `§893 1201 05732` | `Characters` | `§893120105732` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `1893 1201 05732` | `1893120105732` |
