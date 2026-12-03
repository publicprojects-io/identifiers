---
title: "Test vectors: Unique Master Citizen Number (EMŠO) (Slovenia)"
identifier: slovenija-emso
version: 0.1.0
status: accepted
---

# Test vectors: Unique Master Citizen Number (EMŠO) (Slovenia)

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
| <a id="tv-1"></a>TV-1 | `0101006500006` | `Ok` | `0101006500006` |
| <a id="tv-2"></a>TV-2 | `0101006500007` | `Checksum` | `0101006500007` |
| <a id="tv-3"></a>TV-3 | `3102006500006` | `Date` | `3102006500006` |
| <a id="tv-4"></a>TV-4 | `010100650000` | `Length` | `010100650000` |
| <a id="tv-5"></a>TV-5 | `010100650000x` | `Characters` | `010100650000x` |
| <a id="tv-6"></a>TV-6 | `2902000500004` | `Ok` | `2902000500004` |
| <a id="tv-7"></a>TV-7 | `0101006500030` | `Ok` | `0101006500030` |
| <a id="tv-8"></a>TV-8 | `0101006500090` | `Checksum` | `0101006500090` |
| <a id="tv-9"></a>TV-9 | `2902900500004` | `Date` | `2902900500004` |
| <a id="tv-10"></a>TV-10 | `§101006500006` | `Characters` | `§101006500006` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `0101006500006` | `0101006500006` |
