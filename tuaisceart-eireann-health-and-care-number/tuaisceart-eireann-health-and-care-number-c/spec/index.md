# Spec: Health and Care (H&C) Number (Tuaisceart Eireann) — C

- **Package**: `tuaisceart-eireann-health-and-care-number-with-c`
- **Source**: [`src/tuaisceart_eireann_health_and_care_number.c`](../src/tuaisceart_eireann_health_and_care_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `tuaisceart-eireann-health-and-care-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `tuaisceart-eireann-health-and-care-number` components and validator; [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann) |
| ISO 3166 code | `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes |

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

Where a person finds it: HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Normalization

### `size_t tuaisceart_eireann_health_and_care_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `943 476 5919` | `9434765919` |
| `943 476 5900` | `9434765900` |
| `999 999 9999` | `9999999999` |
| `943 476 5918` | `9434765918` |
| `943 476 5960` | `9434765960` |
| `943 476 591` | `943476591` |
| `943 476 59190` | `94347659190` |
| `943 476 591X` | `943476591X` |

## Contract

### `tuaisceart_eireann_health_and_care_number_result tuaisceart_eireann_health_and_care_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK`, `Err(Error::K)` ↔ `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_K`).

- `tuaisceart_eireann_health_and_care_number_validate` returns `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS`.
- `tuaisceart_eireann_health_and_care_number_is_valid(x)` is true exactly when `tuaisceart_eireann_health_and_care_number_validate(x)` is `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK`.
- `tuaisceart_eireann_health_and_care_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `tuaisceart_eireann_health_and_care_number_parse(x, &v)` returns what `tuaisceart_eireann_health_and_care_number_validate(x)` returns; on `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `tuaisceart_eireann_health_and_care_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `9434765919` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `943 476 5900` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `999 999 9999` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `943 476 5918` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `943 476 5960` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `943 476 591` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH` |
| `943 476 59190` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH` |
| `943 476 591X` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` |
| (empty string) | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` |
| `9434765080` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `9434765030` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `9434765918` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `§43 476 5919` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` |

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
2. the code in `src/tuaisceart_eireann_health_and_care_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` component documentation.
