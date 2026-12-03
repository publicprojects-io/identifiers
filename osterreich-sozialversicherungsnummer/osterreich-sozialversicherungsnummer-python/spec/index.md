# Spec: Social Insurance Number (SVNR) (Austria) — Python

- **Package**: `publicprojects-osterreich-sozialversicherungsnummer`
- **Source**: [`src/publicprojects_osterreich_sozialversicherungsnummer/__init__.py`](../src/publicprojects_osterreich_sozialversicherungsnummer/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `osterreich-sozialversicherungsnummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `osterreich-sozialversicherungsnummer` components and validator; [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Austria (Österreich) |
| ISO 3166 code | `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes |

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

Where a person finds it: Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Normalization

### `compact(value: str) -> str`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1237 010180` | `1237010180` |
| `1238 010180` | `1238010180` |
| `1237 320180` | `1237320180` |
| `1237 01018` | `123701018` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.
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
- `OsterreichSozialversicherungsnummer.parse(x)` (and `OsterreichSozialversicherungsnummer(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `OsterreichSozialversicherungsnummer.try_parse(x)` is `None` exactly when `parse` would raise.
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
| `1237 010180` | `None` |
| `1238 010180` | `ErrorKind.CHECKSUM` |
| `1237 320180` | `ErrorKind.DATE` |
| `1237 01018` | `ErrorKind.LENGTH` |
| `0237010180` | `ErrorKind.STRUCTURE` |
| `§237 010180` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_osterreich_sozialversicherungsnummer/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` component documentation.
