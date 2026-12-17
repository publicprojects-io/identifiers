# Spec: National Register Number (NRN) (Belgium)

- **Crate**: `belgique-numero-de-registre-national`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `belgique-numero-de-registre-national` components and validator; [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

## Identifier

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien) |
| ISO 3166 code | `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes |

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

Where a person finds it: Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Normalization

### `compact(value: &str) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `85.07.30-033.28` | `85073003328` |
| `85.07.30-033.29` | `85073003329` |
| `85.19.30-033.28` | `85193003328` |
| `85.07.32-033.28` | `85073203328` |
| `85.07.30-000.28` | `85073000028` |
| `85.07.30-033.2` | `8507300332` |
| `85.07.30-033.2x` | `8507300332x` |
| `20.01.01-001.37` | `20010100137` |
| `00.01.01-001.05` | `00010100105` |
| `85.27.30-033.71` | `85273003371` |
| `85.47.30-033.17` | `85473003317` |
| `85.00.00-001.38` | `85000000138` |
| `85.13.01-001.00` | `85130100100` |
| `85.07.30-000.61` | `85073000061` |

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Date`: the embedded date of birth is not a real calendar date.
4. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Ok(())` means well formed, not issued.

### `is_valid(value: &str) -> bool`

- `is_valid(x) == validate(x).is_ok()`.

### `BelgiqueNumeroDeRegistreNational`

- `BelgiqueNumeroDeRegistreNational::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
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
| `85.07.30-033.28` | `Ok(())` |
| `85.07.30-033.29` | `Err(Error::Checksum)` |
| `85.19.30-033.28` | `Err(Error::Date)` |
| `85.07.32-033.28` | `Err(Error::Date)` |
| `85.07.30-000.28` | `Err(Error::Structure)` |
| `85.07.30-033.2` | `Err(Error::Length)` |
| `85.07.30-033.2x` | `Err(Error::Characters)` |
| `20.01.01-001.37` | `Ok(())` |
| `00.01.01-001.05` | `Ok(())` |
| `85.27.30-033.71` | `Ok(())` |
| `85.47.30-033.17` | `Ok(())` |
| `85.00.00-001.38` | `Ok(())` |
| `85.13.01-001.00` | `Err(Error::Date)` |
| `85.07.30-000.61` | `Err(Error::Structure)` |
| `§5.07.30-033.28` | `Err(Error::Characters)` |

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` component documentation.
