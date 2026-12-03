---
title: "Test vectors: Individual Identification Number (IIN) (Kazakhstan)"
identifier: qazaqstan-zheke-saikestendiru-nomiri
version: 0.1.0
status: accepted
---

# Test vectors: Individual Identification Number (IIN) (Kazakhstan)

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
| <a id="tv-1"></a>TV-1 | `950101300016` | `Ok` | `950101300016` |
| <a id="tv-2"></a>TV-2 | `850101701234` | `Structure` | `850101701234` |
| <a id="tv-3"></a>TV-3 | `851301501234` | `Date` | `851301501234` |
| <a id="tv-4"></a>TV-4 | `8501015012` | `Length` | `8501015012` |
| <a id="tv-5"></a>TV-5 | `050101300016` | `Checksum` | `050101300016` |
| <a id="tv-6"></a>TV-6 | `§50101300016` | `Characters` | `§50101300016` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `950101300016` | `950101300016` |
