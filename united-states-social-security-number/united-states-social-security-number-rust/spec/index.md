# Spec: Social Security Number (SSN) (United States)

- **Crate**: `united-states-social-security-number`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `united-states-social-security-number` components and validator; [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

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

### `compact(value: &str) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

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

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Ok(())` means well formed, not issued.

### `is_valid(value: &str) -> bool`

- `is_valid(x) == validate(x).is_ok()`.

### `UnitedStatesSocialSecurityNumber`

- `UnitedStatesSocialSecurityNumber::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
- `FromStr` and `TryFrom<&str>` behave exactly as `parse`.
- `as_str`, `into_string`, `Display` and `AsRef<str>` give the compact form.
- `Eq`, `Ord` and `Hash` compare the compact form.

### `Error`

| Variant | Display text | Reachable in this crate |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | no |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | yes |

An `Error` carries no part of the input.

## Worked examples

Each row is asserted by the crate's tests.

| Input | `validate` |
|---|---|
| `123-45-6789` | `Ok(())` |
| `899-99-9999` | `Ok(())` |
| `000-12-3456` | `Err(Error::Structure)` |
| `666-12-3456` | `Err(Error::Structure)` |
| `900-12-3456` | `Err(Error::Structure)` |
| `123-00-6789` | `Err(Error::Structure)` |
| `123-45-0000` | `Err(Error::Structure)` |
| `123-45-678` | `Err(Error::Length)` |
| `123-45-678x` | `Err(Error::Characters)` |
| `000-45-6789` | `Err(Error::Structure)` |
| `666-45-6789` | `Err(Error::Structure)` |
| `900-45-6789` | `Err(Error::Structure)` |
| `§23-45-6789` | `Err(Error::Characters)` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no input panics, including empty strings, multi-byte characters at any position and
  strings of any length.
- No `unsafe`, no dependencies, no code shared with other crates.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file;
2. the code in `src/lib.rs`;
3. the rustdoc and the README;
4. the tests, including the worked examples table above.

## References

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` component documentation.
