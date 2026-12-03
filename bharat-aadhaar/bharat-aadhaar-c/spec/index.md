# Spec: Aadhaar (India) — C

- **Package**: `bharat-aadhaar-with-c`
- **Source**: [`src/bharat_aadhaar.c`](../src/bharat_aadhaar.c)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-aadhaar`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-aadhaar` components and validator; [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Check digit | yes |

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

Where a person finds it: Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Normalization

### `size_t bharat_aadhaar_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `2341 2341 2346` | `234123412346` |
| `1341 2341 2346` | `134123412346` |
| `2341 2341 2345` | `234123412345` |

## Contract

### `bharat_aadhaar_result bharat_aadhaar_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
- The rules are tried in this order and the first broken is returned:

1. `BHARAT_AADHAAR_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BHARAT_AADHAAR_LENGTH`: too few or too many characters once separators are removed.
3. `BHARAT_AADHAAR_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `BHARAT_AADHAAR_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `BHARAT_AADHAAR_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `BHARAT_AADHAAR_OK`, `Err(Error::K)` ↔ `BHARAT_AADHAAR_K`).

- `bharat_aadhaar_validate` returns `BHARAT_AADHAAR_OK` (zero) or exactly one of the five error kinds; `NULL` gives `BHARAT_AADHAAR_CHARACTERS`.
- `bharat_aadhaar_is_valid(x)` is true exactly when `bharat_aadhaar_validate(x)` is `BHARAT_AADHAAR_OK`.
- `bharat_aadhaar_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `bharat_aadhaar_parse(x, &v)` returns what `bharat_aadhaar_validate(x)` returns; on `BHARAT_AADHAAR_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `bharat_aadhaar_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BHARAT_AADHAAR_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `BHARAT_AADHAAR_LENGTH` | `the wrong number of characters` | yes |
| `BHARAT_AADHAAR_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `BHARAT_AADHAAR_DATE` | `an embedded date that is not a real calendar date` | no |
| `BHARAT_AADHAAR_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `2341 2341 2346` | `BHARAT_AADHAAR_OK` |
| `2345678901` | `BHARAT_AADHAAR_LENGTH` |
| `23456789012x` | `BHARAT_AADHAAR_CHARACTERS` |
| `1341 2341 2346` | `BHARAT_AADHAAR_STRUCTURE` |
| `2341 2341 2345` | `BHARAT_AADHAAR_CHECKSUM` |
| `§341 2341 2346` | `BHARAT_AADHAAR_CHARACTERS` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/bharat_aadhaar.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` component documentation.
