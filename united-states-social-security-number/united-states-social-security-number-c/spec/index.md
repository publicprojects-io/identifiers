# Spec: Social Security Number (SSN) (United States) — C

- **Package**: `united-states-social-security-number-with-c`
- **Source**: [`src/united_states_social_security_number.c`](../src/united_states_social_security_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `united-states-social-security-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-states-social-security-number` components and validator; [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United States |
| ISO 3166 code | `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published |

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

Where a person finds it: Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Normalization

### `size_t united_states_social_security_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `123-45-6789` | `123456789` |
| `899-99-9999` | `899999999` |
| `000-12-3456` | `000123456` |
| `666-12-3456` | `666123456` |
| `900-12-3456` | `900123456` |
| `123-00-6789` | `123006789` |
| `123-45-0000` | `123450000` |
| `123-45-678` | `12345678` |
| `123-45-678x` | `12345678x` |
| `000-45-6789` | `000456789` |
| `666-45-6789` | `666456789` |
| `900-45-6789` | `900456789` |

## Contract

### `united_states_social_security_number_result united_states_social_security_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
- The rules are tried in this order and the first broken is returned:

1. `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK`, `Err(Error::K)` ↔ `UNITED_STATES_SOCIAL_SECURITY_NUMBER_K`).

- `united_states_social_security_number_validate` returns `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS`.
- `united_states_social_security_number_is_valid(x)` is true exactly when `united_states_social_security_number_validate(x)` is `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK`.
- `united_states_social_security_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `united_states_social_security_number_parse(x, &v)` returns what `united_states_social_security_number_validate(x)` returns; on `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `united_states_social_security_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` |
| `899-99-9999` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` |
| `000-12-3456` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `666-12-3456` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `900-12-3456` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `123-00-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `123-45-0000` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `123-45-678` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH` |
| `123-45-678x` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` |
| `000-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `666-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `900-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `§23-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` |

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
2. the code in `src/united_states_social_security_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` component documentation.
