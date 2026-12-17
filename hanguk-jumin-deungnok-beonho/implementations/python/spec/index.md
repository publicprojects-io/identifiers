# Spec: Resident Registration Number (RRN) (South Korea) — Python

- **Package**: `publicprojects-hanguk-jumin-deungnok-beonho`
- **Source**: [`src/publicprojects_hanguk_jumin_deungnok_beonho/__init__.py`](../src/publicprojects_hanguk_jumin_deungnok_beonho/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `hanguk-jumin-deungnok-beonho`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `hanguk-jumin-deungnok-beonho` components and validator; [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)) |
| ISO 3166 code | `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Check digit | none published |

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

Where a person finds it: Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Normalization

### `compact(value: str) -> str`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `800101-1234567` | `8001011234567` |
| `000229-3000000` | `0002293000000` |
| `000229-1000000` | `0002291000000` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `None` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind).

- `is_valid(x)` is true exactly when `validate(x)` is `None`.
- `HangukJuminDeungnokBeonho.parse(x)` (and `HangukJuminDeungnokBeonho(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `HangukJuminDeungnokBeonho.try_parse(x)` is `None` exactly when `parse` would raise.
- `.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.
- A value that is not a `str` raises `TypeError` from every function.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | no |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | yes |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `800101-1234567` | `None` |
| `000229-3000000` | `None` |
| `000229-1000000` | `ErrorKind.DATE` |
| `800101123456` | `ErrorKind.LENGTH` |
| `§00101-1234567` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_hanguk_jumin_deungnok_beonho/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` component documentation.
