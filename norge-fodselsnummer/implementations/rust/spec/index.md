# Spec: Birth Number / 11-digit Personal ID (Norway)

- **Crate**: `norge-fodselsnummer`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `norge-fodselsnummer` components and validator; [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

## Identifier

| | |
|---|---|
| Country | Norway (Norge) |
| ISO 3166 code | `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes |

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

Where a person finds it: Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Normalization

### `compact(value: &str) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `01010750160` | `01010750160` |

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Date`: the embedded date of birth is not a real calendar date.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Ok(())` means well formed, not issued.

### `is_valid(value: &str) -> bool`

- `is_valid(x) == validate(x).is_ok()`.

### `NorgeFodselsnummer`

- `NorgeFodselsnummer::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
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
| `Structure` | `a structural rule of the scheme is broken` | no |

An `Error` carries no part of the input.

## Worked examples

Each row is asserted by the crate's tests.

| Input | `validate` |
|---|---|
| `01010750160` | `Ok(())` |
| `0101851000` | `Err(Error::Length)` |
| `0101851000x` | `Err(Error::Characters)` |
| `81010750160` | `Err(Error::Date)` |
| `11010750160` | `Err(Error::Checksum)` |
| `§1010750160` | `Err(Error::Characters)` |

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` component documentation.
