# Spec: Hong Kong Identity Card Number (Hong Kong) — C++

- **Package**: `hong-kong-identity-card-with-cpp`
- **Source**: [`include/publicprojects/hong_kong_identity_card.hpp`](../include/publicprojects/hong_kong_identity_card.hpp)
- **Status**: implemented
- **Twin**: the Rust crate `hong-kong-identity-card`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `hong-kong-identity-card` components and validator; [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)) |
| ISO 3166 code | `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes |

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

Where a person finds it: Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Normalization

### `std::string compact(std::string_view value)`

- The identifier as the validator reads it: separators removed (also removes the brackets around the check digit); nothing else is touched.
- Total over strings; never throws except std::bad_alloc.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `A123456(3)` | `A1234563` |
| `A123456(4)` | `A1234564` |
| `123456AB(3)` | `123456AB3` |
| `A12345(3)` | `A123453` |
| `a123456(3)` | `a1234563` |
| `AB123402(A)` | `AB123402A` |
| `A123404(0)` | `A1234040` |
| `ABC12345(6)` | `ABC123456` |
| `A123456(B)` | `A123456B` |

## Contract

### `std::optional<error_kind> validate(std::string_view value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).
- The rules are tried in this order and the first broken is returned:

1. `error_kind::characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `error_kind::structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
3. `error_kind::length`: too few or too many characters once separators are removed.
4. `error_kind::checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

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
| `error_kind::checksum` | `the check digit or check letter does not match` | yes |
| `error_kind::date` | `an embedded date that is not a real calendar date` | no |
| `error_kind::structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `A123456(3)` | `std::nullopt` |
| `A1234563` | `std::nullopt` |
| `A123456(4)` | `error_kind::checksum` |
| `123456AB(3)` | `error_kind::structure` |
| `A12345(3)` | `error_kind::length` |
| `a123456(3)` | `error_kind::characters` |
| `AB123402(A)` | `std::nullopt` |
| `A123404(0)` | `std::nullopt` |
| `ABC12345(6)` | `error_kind::structure` |
| `A123456(B)` | `error_kind::structure` |
| `§123456(3)` | `error_kind::characters` |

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
2. the code in `include/publicprojects/hong_kong_identity_card.hpp`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` component documentation.
