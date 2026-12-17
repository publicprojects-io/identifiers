# Spec: Qatar ID Number (QID) (Qatar) — C

- **Package**: `qatar-al-raqm-al-shakhsi-with-c`
- **Source**: [`src/qatar_al_raqm_al_shakhsi.c`](../src/qatar_al_raqm_al_shakhsi.c)
- **Status**: implemented
- **Twin**: the Rust crate `qatar-al-raqm-al-shakhsi`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `qatar-al-raqm-al-shakhsi` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)) |
| ISO 3166 code | `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Check digit | none published |

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

Where a person finds it: Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

## Format

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Normalization

### `size_t qatar_al_raqm_al_shakhsi_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `28563412345` | `28563412345` |

## Contract

### `qatar_al_raqm_al_shakhsi_result qatar_al_raqm_al_shakhsi_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `QATAR_AL_RAQM_AL_SHAKHSI_LENGTH`: too few or too many characters once separators are removed.
3. `QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `QATAR_AL_RAQM_AL_SHAKHSI_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `QATAR_AL_RAQM_AL_SHAKHSI_OK`, `Err(Error::K)` ↔ `QATAR_AL_RAQM_AL_SHAKHSI_K`).

- `qatar_al_raqm_al_shakhsi_validate` returns `QATAR_AL_RAQM_AL_SHAKHSI_OK` (zero) or exactly one of the five error kinds; `NULL` gives `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS`.
- `qatar_al_raqm_al_shakhsi_is_valid(x)` is true exactly when `qatar_al_raqm_al_shakhsi_validate(x)` is `QATAR_AL_RAQM_AL_SHAKHSI_OK`.
- `qatar_al_raqm_al_shakhsi_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `qatar_al_raqm_al_shakhsi_parse(x, &v)` returns what `qatar_al_raqm_al_shakhsi_validate(x)` returns; on `QATAR_AL_RAQM_AL_SHAKHSI_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `qatar_al_raqm_al_shakhsi_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `QATAR_AL_RAQM_AL_SHAKHSI_LENGTH` | `the wrong number of characters` | yes |
| `QATAR_AL_RAQM_AL_SHAKHSI_CHECKSUM` | `the check digit or check letter does not match` | no |
| `QATAR_AL_RAQM_AL_SHAKHSI_DATE` | `an embedded date that is not a real calendar date` | no |
| `QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `28563412345` | `QATAR_AL_RAQM_AL_SHAKHSI_OK` |
| `2856341234` | `QATAR_AL_RAQM_AL_SHAKHSI_LENGTH` |
| `18563412345` | `QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE` |
| `§8563412345` | `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS` |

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
2. the code in `src/qatar_al_raqm_al_shakhsi.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` component documentation.
