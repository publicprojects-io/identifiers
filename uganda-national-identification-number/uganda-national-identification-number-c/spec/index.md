# Spec: National Identification Number (NIN) (Uganda) — C

- **Package**: `uganda-national-identification-number-with-c`
- **Source**: [`src/uganda_national_identification_number.c`](../src/uganda_national_identification_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `uganda-national-identification-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `uganda-national-identification-number` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Uganda |
| ISO 3166 code | `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
| Check digit | none published |

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

Where a person finds it: Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Normalization

### `size_t uganda_national_identification_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `CM90123456ABCD` | `CM90123456ABCD` |

## Contract

### `uganda_national_identification_number_result uganda_national_identification_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.
- The rules are tried in this order and the first broken is returned:

1. `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK`, `Err(Error::K)` ↔ `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_K`).

- `uganda_national_identification_number_validate` returns `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_CHARACTERS`.
- `uganda_national_identification_number_is_valid(x)` is true exactly when `uganda_national_identification_number_validate(x)` is `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK`.
- `uganda_national_identification_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `uganda_national_identification_number_parse(x, &v)` returns what `uganda_national_identification_number_validate(x)` returns; on `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `uganda_national_identification_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `CM90123456ABCD` | `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK` |
| `CM90123456ABC` | `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_LENGTH` |
| `C190123456ABCD` | `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_STRUCTURE` |
| `CM9012345AABCD` | `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_STRUCTURE` |
| `CF85012345678X` | `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_OK` |
| `§M90123456ABCD` | `UGANDA_NATIONAL_IDENTIFICATION_NUMBER_CHARACTERS` |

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
2. the code in `src/uganda_national_identification_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` component documentation.
