---
title: "Test vectors: Swiss Social Security Number (AHV/AVS Number) (Switzerland)"
identifier: schweiz-ahv-nummer
version: 0.1.0
status: accepted
---

# Test vectors: Swiss Social Security Number (AHV/AVS Number) (Switzerland)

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
| <a id="tv-1"></a>TV-1 | `756.9217.0769.85` | `Ok` | `7569217076985` |
| <a id="tv-2"></a>TV-2 | `756.9217.0769.84` | `Checksum` | `7569217076984` |
| <a id="tv-3"></a>TV-3 | `757.9217.0769.85` | `Structure` | `7579217076985` |
| <a id="tv-4"></a>TV-4 | `756.9217.0769.8` | `Length` | `756921707698` |
| <a id="tv-5"></a>TV-5 | `756.9217.0769.8x` | `Characters` | `756921707698x` |
| <a id="tv-6"></a>TV-6 | `756.9217.0706.00` | `Ok` | `7569217070600` |
| <a id="tv-7"></a>TV-7 | `755.9217.0769.85` | `Structure` | `7559217076985` |
| <a id="tv-8"></a>TV-8 | `§56.9217.0769.85` | `Characters` | `§569217076985` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `756.9217.0769.85` | `7569217076985` |
| <a id="cv-2"></a>CV-2 | `756.9217.0769.84` | `7569217076984` |
| <a id="cv-3"></a>CV-3 | `757.9217.0769.85` | `7579217076985` |
| <a id="cv-4"></a>CV-4 | `756.9217.0769.8` | `756921707698` |
| <a id="cv-5"></a>CV-5 | `756.9217.0769.8x` | `756921707698x` |
| <a id="cv-6"></a>CV-6 | `756.9217.0706.00` | `7569217070600` |
| <a id="cv-7"></a>CV-7 | `755.9217.0769.85` | `7559217076985` |
