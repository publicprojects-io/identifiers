# Spec: Italian Fiscal Code (CF) (Italy)

- **Crate**: `italia-codice-fiscale`
- **Module**: [`src/lib.rs`](../src/lib.rs)
- **Status**: implemented
- **Rules source**: Lily Design System `italia-codice-fiscale` components and validator; [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)

This file is the contract for the crate and the source of truth. Where the code, the rustdoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others into line in the same change.

## Identifier

| | |
|---|---|
| Country | Italy (Italia) |
| ISO 3166 code | `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes |

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

Where a person finds it: Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Normalization

### `compact(value: &str) -> String`

- The identifier as the validator reads it: separators removed (removes spaces only); nothing else is touched.
- Total: returns for every input and never panics.
- Idempotent: `compact(&compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `RSSMRA85T10A562S` | `RSSMRA85T10A562S` |

## Contract

### `validate(value: &str) -> Result<(), Error>`

- Validates `compact(value)`; therefore `validate(x) == validate(&compact(x))`.
- Rules: Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.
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

### `ItaliaCodiceFiscale`

- `ItaliaCodiceFiscale::parse(x)` is `Err(e)` iff `validate(x) == Err(e)`, and otherwise holds `compact(x)`.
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
| `RSSMRA85T10A562S` | `Ok(())` |
| `RSSMRA85T10A562T` | `Err(Error::Checksum)` |
| `RSSMRA85F10A562S` | `Err(Error::Date)` |
| `RSSMRA85T32A562S` | `Err(Error::Date)` |
| `1SSMRA85T10A562S` | `Err(Error::Structure)` |
| `RSSMRA85T10A562` | `Err(Error::Length)` |
| `rssmra85t10a562s` | `Err(Error::Characters)` |
| `RSSMRA62B25E205I` | `Ok(())` |
| `RSSMRA62B25E205Y` | `Err(Error::Checksum)` |
| `RSSMRA85T50A562W` | `Ok(())` |
| `RSSMRA85T10A56NH` | `Ok(())` |
| `RSSMRA85G10A562S` | `Err(Error::Date)` |
| `RSSMRA85B70A562S` | `Err(Error::Date)` |
| `RSSMRA85T101562S` | `Err(Error::Structure)` |
| `§SSMRA85T10A562S` | `Err(Error::Characters)` |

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` component documentation.
