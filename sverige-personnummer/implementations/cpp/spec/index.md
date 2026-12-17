# Spec: Personal Identity Number (Sweden) — C++

- **Package**: `sverige-personnummer-with-cpp`
- **Source**: [`include/publicprojects/sverige_personnummer.hpp`](../include/publicprojects/sverige_personnummer.hpp)
- **Status**: implemented
- **Twin**: the Rust crate `sverige-personnummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `sverige-personnummer` components and validator; [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Sweden (Sverige) |
| ISO 3166 code | `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes |

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

Where a person finds it: Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Normalization

### `std::string compact(std::string_view value)`

- The identifier as the validator reads it: separators removed (also removes "+"); nothing else is touched.
- Total over strings; never throws except std::bad_alloc.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `811218-9876` | `8112189876` |
| `811228-9874` | `8112289874` |
| `19811228-9874` | `198112289874` |
| `811228-9875` | `8112289875` |
| `19810230-9874` | `198102309874` |
| `811228-987` | `811228987` |
| `81122x-9874` | `81122x9874` |
| `811218+9876` | `8112189876` |
| `811278-9873` | `8112789873` |
| `20000229-2399` | `200002292399` |
| `19000229-2399` | `190002292399` |
| `19811218-9877` | `198112189877` |

## Contract

### `std::optional<error_kind> validate(std::string_view value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.
- The rules are tried in this order and the first broken is returned:

1. `error_kind::characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `error_kind::length`: too few or too many characters once separators are removed.
3. `error_kind::date`: the embedded date of birth is not a real calendar date.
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
| `error_kind::date` | `an embedded date that is not a real calendar date` | yes |
| `error_kind::structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `811218-9876` | `std::nullopt` |
| `811228-9874` | `std::nullopt` |
| `19811228-9874` | `std::nullopt` |
| `198112289874` | `std::nullopt` |
| `198102909874` | `error_kind::date` |
| `811228-9875` | `error_kind::checksum` |
| `19810230-9874` | `error_kind::date` |
| `811228-987` | `error_kind::length` |
| `81122x-9874` | `error_kind::characters` |
| `811218+9876` | `std::nullopt` |
| `811278-9873` | `std::nullopt` |
| `20000229-2399` | `std::nullopt` |
| `19000229-2399` | `error_kind::date` |
| `19811218-9877` | `error_kind::checksum` |
| `§11218-9876` | `error_kind::characters` |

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
2. the code in `include/publicprojects/sverige_personnummer.hpp`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` component documentation.
