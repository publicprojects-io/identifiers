---
title: "Test vectors: Citizen Identification Number (CCCD) (Viet Nam)"
identifier: viet-nam-can-cuoc-cong-dan
version: 0.1.0
status: accepted
---

# Test vectors: Citizen Identification Number (CCCD) (Viet Nam)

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
| <a id="tv-1"></a>TV-1 | `001 0 80 123456` | `Ok` | `001080123456` |
| <a id="tv-2"></a>TV-2 | `00108012345` | `Length` | `00108012345` |
| <a id="tv-3"></a>TV-3 | `§01 0 80 123456` | `Characters` | `§01080123456` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `001 0 80 123456` | `001080123456` |
