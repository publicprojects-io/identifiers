# Spec: National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) — C

- **Package**: `singapore-national-registration-identity-card-with-c`
- **Source**: [`src/singapore_national_registration_identity_card.c`](../src/singapore_national_registration_identity_card.c)
- **Status**: implemented
- **Twin**: the Rust crate `singapore-national-registration-identity-card`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `singapore-national-registration-identity-card` components and validator; [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Singapore |
| ISO 3166 code | `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes |

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

Where a person finds it: Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Normalization

### `size_t singapore_national_registration_identity_card_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `S1234567D` | `S1234567D` |

## Contract

### `singapore_national_registration_identity_card_result singapore_national_registration_identity_card_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
- The rules are tried in this order and the first broken is returned:

1. `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH`: too few or too many characters once separators are removed.
3. `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK`, `Err(Error::K)` ↔ `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_K`).

- `singapore_national_registration_identity_card_validate` returns `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS`.
- `singapore_national_registration_identity_card_is_valid(x)` is true exactly when `singapore_national_registration_identity_card_validate(x)` is `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK`.
- `singapore_national_registration_identity_card_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `singapore_national_registration_identity_card_parse(x, &v)` returns what `singapore_national_registration_identity_card_validate(x)` returns; on `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `singapore_national_registration_identity_card_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH` | `the wrong number of characters` | yes |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_DATE` | `an embedded date that is not a real calendar date` | no |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `S1234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `T1234567J` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `F1234567N` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `G1234567X` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `S1234567` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH` |
| `01234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE` |
| `F1234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM` |
| `§1234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS` |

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
2. the code in `src/singapore_national_registration_identity_card.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` component documentation.
