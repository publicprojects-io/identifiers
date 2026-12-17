# Spec: Personal Code (Latvia)

- **Crate**: `latvija-personas-kods`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `latvija-personas-kods` components and validator; [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

## Identifier

| | |
|---|---|
| Country | Latvia (Latvija) |
| ISO 3166 code | `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes |

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

Where a person finds it: Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Normalization

### `compact(value: &str) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `161175-19997` | `16117519997` |
| `161175-19998` | `16117519998` |
| `311175-19997` | `31117519997` |
| `161175-39997` | `16117539997` |
| `161175-1999` | `1611751999` |
| `161175-1999x` | `1611751999x` |
| `290200-20017` | `29020020017` |
| `290200-00017` | `29020000017` |

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.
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

### `LatvijaPersonasKods`

- `LatvijaPersonasKods::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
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
| `161175-19997` | `Ok(())` |
| `32123456789` | `Ok(())` |
| `161175-19998` | `Err(Error::Checksum)` |
| `311175-19997` | `Err(Error::Date)` |
| `161175-39997` | `Err(Error::Structure)` |
| `161175-1999` | `Err(Error::Length)` |
| `161175-1999x` | `Err(Error::Characters)` |
| `32009999999` | `Ok(())` |
| `290200-20017` | `Ok(())` |
| `290200-00017` | `Err(Error::Date)` |
| `§61175-19997` | `Err(Error::Characters)` |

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` component documentation.
