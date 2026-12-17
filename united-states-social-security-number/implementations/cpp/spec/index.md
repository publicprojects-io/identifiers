# Spec: Social Security Number (SSN) (United States) — C++

- **Package**: `united-states-social-security-number-with-cpp`
- **Source**: [`include/publicprojects/united_states_social_security_number.hpp`](../include/publicprojects/united_states_social_security_number.hpp)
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

### `std::string compact(std::string_view value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never throws except std::bad_alloc.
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

### `std::optional<error_kind> validate(std::string_view value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
- The rules are tried in this order and the first broken is returned:

1. `error_kind::characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `error_kind::length`: too few or too many characters once separators are removed.
3. `error_kind::structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `std::nullopt` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `std::nullopt`, `Err(Error::K)` ↔ `error_kind::k`).

- `validate` returns either `std::nullopt` or one `error_kind`.
- `is_valid(x)` is true exactly when `validate(x)` is `std::nullopt`.
- `identifier::parse(x)` throws `identifier_error` with `kind()` `e` exactly when `validate(x)` returns `e`; otherwise it returns an `identifier` holding `compact(x)`. `identifier::try_parse(x)` returns `std::nullopt` instead of throwing.
- `identifier::value()` is the compact form; two values compare equal when their compact forms are equal, and order as their compact forms do.
- `describe(k)` and `identifier_error::what()` give the fixed description of the kind, never any part of the input.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `error_kind::characters` | `characters that cannot appear in this identifier` | yes |
| `error_kind::length` | `the wrong number of characters` | yes |
| `error_kind::checksum` | `the check digit or check letter does not match` | no |
| `error_kind::date` | `an embedded date that is not a real calendar date` | no |
| `error_kind::structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123-45-6789` | `std::nullopt` |
| `899-99-9999` | `std::nullopt` |
| `000-12-3456` | `error_kind::structure` |
| `666-12-3456` | `error_kind::structure` |
| `900-12-3456` | `error_kind::structure` |
| `123-00-6789` | `error_kind::structure` |
| `123-45-0000` | `error_kind::structure` |
| `123-45-678` | `error_kind::length` |
| `123-45-678x` | `error_kind::characters` |
| `000-45-6789` | `error_kind::structure` |
| `666-45-6789` | `error_kind::structure` |
| `900-45-6789` | `error_kind::structure` |
| `§23-45-6789` | `error_kind::characters` |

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
2. the code in `include/publicprojects/united_states_social_security_number.hpp`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` component documentation.
