---
title: "Test vectors: Unique Identification Code (CUI) (Guatemala)"
identifier: guatemala-codigo-unico-de-identificacion
version: 0.1.1
status: accepted
---

# Test vectors: Unique Identification Code (CUI) (Guatemala)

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
| <a id="tv-1"></a>TV-1 | `2643 13860 0101` | `Ok` | `2643138600101` |
| <a id="tv-2"></a>TV-2 | `2643138602301` | `Structure` | `2643138602301` |
| <a id="tv-3"></a>TV-3 | `2643138600118` | `Structure` | `2643138600118` |
| <a id="tv-4"></a>TV-4 | `2643138600117` | `Ok` | `2643138600117` |
| <a id="tv-5"></a>TV-5 | `264313860010` | `Length` | `264313860010` |
| <a id="tv-6"></a>TV-6 | `§643 13860 0101` | `Characters` | `§643138600101` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `2643 13860 0101` | `2643138600101` |
