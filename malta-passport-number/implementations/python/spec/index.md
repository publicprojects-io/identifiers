# Spec: National Passport Number (Malta) — Python

- **Package**: `publicprojects-malta-passport-number`
- **Source**: [`src/publicprojects_malta_passport_number/__init__.py`](../src/publicprojects_malta_passport_number/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `malta-passport-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `malta-passport-number` components and validator; [Maltese passport](https://en.wikipedia.org/wiki/Maltese_passport)

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Malta |
| ISO 3166 code | `MT` |
| Identifier | National Passport Number |
| Native name | Numru tal-Passaport |
| Check digit | none published |

Seven numerical digits, issued by Identity Malta (formerly the Civil Registration Directorate).

Where a person finds it: Maltese passport (Passaport) issued by Identity Malta.

## Format

7 numerical digits issued by the Civil Registration Directorate.

## Normalization

### `compact(value: str) -> str`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1234567` | `1234567` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Seven digits, issued by the Civil Registration Directorate. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `None` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind).

- `is_valid(x)` is true exactly when `validate(x)` is `None`.
- `MaltaPassportNumber.parse(x)` (and `MaltaPassportNumber(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `MaltaPassportNumber.try_parse(x)` is `None` exactly when `parse` would raise.
- `.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.
- A value that is not a `str` raises `TypeError` from every function.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | no |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234567` | `None` |
| `123456` | `ErrorKind.LENGTH` |
| `§234567` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_malta_passport_number/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [Maltese passport](https://en.wikipedia.org/wiki/Maltese_passport)
- Lily Design System `malta-passport-number-input` and `malta-passport-number-view` component documentation.
