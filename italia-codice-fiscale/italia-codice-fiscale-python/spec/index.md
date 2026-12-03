# Spec: Italian Fiscal Code (CF) (Italy) — Python

- **Package**: `publicprojects-italia-codice-fiscale`
- **Source**: [`src/publicprojects_italia_codice_fiscale/__init__.py`](../src/publicprojects_italia_codice_fiscale/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `italia-codice-fiscale`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `italia-codice-fiscale` components and validator; [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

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

### `compact(value: str) -> str`

- The identifier as the validator reads it: separators removed (removes spaces only); nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `RSSMRA85T10A562S` | `RSSMRA85T10A562S` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ErrorKind.DATE`: the embedded date of birth is not a real calendar date.
5. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `None` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind).

- `is_valid(x)` is true exactly when `validate(x)` is `None`.
- `ItaliaCodiceFiscale.parse(x)` (and `ItaliaCodiceFiscale(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `ItaliaCodiceFiscale.try_parse(x)` is `None` exactly when `parse` would raise.
- `.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.
- A value that is not a `str` raises `TypeError` from every function.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | yes |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `None` |
| `RSSMRA85T10A562T` | `ErrorKind.CHECKSUM` |
| `RSSMRA85F10A562S` | `ErrorKind.DATE` |
| `RSSMRA85T32A562S` | `ErrorKind.DATE` |
| `1SSMRA85T10A562S` | `ErrorKind.STRUCTURE` |
| `RSSMRA85T10A562` | `ErrorKind.LENGTH` |
| `rssmra85t10a562s` | `ErrorKind.CHARACTERS` |
| `RSSMRA62B25E205I` | `None` |
| `RSSMRA62B25E205Y` | `ErrorKind.CHECKSUM` |
| `RSSMRA85T50A562W` | `None` |
| `RSSMRA85T10A56NH` | `None` |
| `RSSMRA85G10A562S` | `ErrorKind.DATE` |
| `RSSMRA85B70A562S` | `ErrorKind.DATE` |
| `RSSMRA85T101562S` | `ErrorKind.STRUCTURE` |
| `§SSMRA85T10A562S` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_italia_codice_fiscale/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` component documentation.
