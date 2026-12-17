---
title: "Test vectors: Civil Registration Number (Mongolia)"
identifier: mongol-registriin-dugaar
version: 0.1.1
status: accepted
---

# Test vectors: Civil Registration Number (Mongolia)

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
| <a id="tv-1"></a>TV-1 | `УБ90010112` | `Ok` | `УБ90010112` |
| <a id="tv-2"></a>TV-2 | `УБ9001011` | `Length` | `УБ9001011` |
| <a id="tv-3"></a>TV-3 | `У190010112` | `Structure` | `У190010112` |
| <a id="tv-4"></a>TV-4 | `УБ90130112` | `Date` | `УБ90130112` |
| <a id="tv-5"></a>TV-5 | `ӨҮ02270934` | `Ok` | `ӨҮ02270934` |
| <a id="tv-6"></a>TV-6 | `уб90010112` | `Characters` | `уб90010112` |
| <a id="tv-7"></a>TV-7 | `UB90010112` | `Characters` | `UB90010112` |
| <a id="tv-8"></a>TV-8 | `§Б90010112` | `Characters` | `§Б90010112` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `УБ90010112` | `УБ90010112` |
