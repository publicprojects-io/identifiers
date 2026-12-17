# Spec: Birth Number / National Identification Number (Czech Republic)

- **Crate**: `cesko-rodne-cislo`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `cesko-rodne-cislo` components and validator; [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

## Identifier

| | |
|---|---|
| Country | Czech Republic (Česko) |
| ISO 3166 code | `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes |

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

Where a person finds it: Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Normalization

### `compact(value: &str) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `736028/5163` | `7360285163` |
| `710319/2745` | `7103192745` |
| `535319/123` | `535319123` |
| `710319/2746` | `7103192746` |
| `711319/2745` | `7113192745` |
| `710319/123` | `710319123` |
| `530101/123` | `530101123` |
| `540101/123` | `540101123` |
| `047101/0012` | `0471010012` |
| `800101/0040` | `8001010040` |
| `010229/0016` | `0102290016` |
| `736028/5164` | `7360285164` |

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Date`: the embedded date of birth is not a real calendar date.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Ok(())` means well formed, not issued.

### `is_valid(value: &str) -> bool`

- `is_valid(x) == validate(x).is_ok()`.

### `CeskoRodneCislo`

- `CeskoRodneCislo::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
- `FromStr` and `TryFrom<&str>` behave exactly as `parse`.
- `as_str`, `into_string`, `Display` and `AsRef<str>` give the compact form.
- `Eq`, `Ord` and `Hash` compare the compact form.

### `Error`

| Variant | Display text | Reachable in this crate |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | yes |
| `Date` | `an embedded date that is not a real calendar date` | yes |
| `Structure` | `a structural rule of the scheme is broken` | yes |

An `Error` carries no part of the input.

## Worked examples

Each row is asserted by the crate's tests.

| Input | `validate` |
|---|---|
| `736028/5163` | `Ok(())` |
| `710319/2745` | `Ok(())` |
| `535319/123` | `Ok(())` |
| `710319/2746` | `Err(Error::Checksum)` |
| `711319/2745` | `Err(Error::Date)` |
| `710319/123` | `Err(Error::Structure)` |
| `71031927` | `Err(Error::Length)` |
| `530101/123` | `Ok(())` |
| `540101/123` | `Err(Error::Structure)` |
| `047101/0012` | `Ok(())` |
| `800101/0040` | `Ok(())` |
| `010229/0016` | `Err(Error::Date)` |
| `736028/5164` | `Err(Error::Checksum)` |
| `§36028/5163` | `Err(Error::Characters)` |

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

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` component documentation.
