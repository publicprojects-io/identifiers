# Spec: Personal Identity Number (Sweden) — C

- **Package**: `sverige-personnummer-with-c`
- **Source**: [`src/sverige_personnummer.c`](../src/sverige_personnummer.c)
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

### `size_t sverige_personnummer_compact(const char *value, char *out, size_t out_size)`

- The identifier as the validator reads it: separators removed (also removes "+"); nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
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

### `sverige_personnummer_result sverige_personnummer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.
- The rules are tried in this order and the first broken is returned:

1. `SVERIGE_PERSONNUMMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SVERIGE_PERSONNUMMER_LENGTH`: too few or too many characters once separators are removed.
3. `SVERIGE_PERSONNUMMER_DATE`: the embedded date of birth is not a real calendar date.
4. `SVERIGE_PERSONNUMMER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SVERIGE_PERSONNUMMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SVERIGE_PERSONNUMMER_OK`, `Err(Error::K)` ↔ `SVERIGE_PERSONNUMMER_K`).

- `sverige_personnummer_validate` returns `SVERIGE_PERSONNUMMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SVERIGE_PERSONNUMMER_CHARACTERS`.
- `sverige_personnummer_is_valid(x)` is true exactly when `sverige_personnummer_validate(x)` is `SVERIGE_PERSONNUMMER_OK`.
- `sverige_personnummer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `sverige_personnummer_parse(x, &v)` returns what `sverige_personnummer_validate(x)` returns; on `SVERIGE_PERSONNUMMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `sverige_personnummer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SVERIGE_PERSONNUMMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SVERIGE_PERSONNUMMER_LENGTH` | `the wrong number of characters` | yes |
| `SVERIGE_PERSONNUMMER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `SVERIGE_PERSONNUMMER_DATE` | `an embedded date that is not a real calendar date` | yes |
| `SVERIGE_PERSONNUMMER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `811218-9876` | `SVERIGE_PERSONNUMMER_OK` |
| `811228-9874` | `SVERIGE_PERSONNUMMER_OK` |
| `19811228-9874` | `SVERIGE_PERSONNUMMER_OK` |
| `198112289874` | `SVERIGE_PERSONNUMMER_OK` |
| `198102909874` | `SVERIGE_PERSONNUMMER_DATE` |
| `811228-9875` | `SVERIGE_PERSONNUMMER_CHECKSUM` |
| `19810230-9874` | `SVERIGE_PERSONNUMMER_DATE` |
| `811228-987` | `SVERIGE_PERSONNUMMER_LENGTH` |
| `81122x-9874` | `SVERIGE_PERSONNUMMER_CHARACTERS` |
| `811218+9876` | `SVERIGE_PERSONNUMMER_OK` |
| `811278-9873` | `SVERIGE_PERSONNUMMER_OK` |
| `20000229-2399` | `SVERIGE_PERSONNUMMER_OK` |
| `19000229-2399` | `SVERIGE_PERSONNUMMER_DATE` |
| `19811218-9877` | `SVERIGE_PERSONNUMMER_CHECKSUM` |
| `§11218-9876` | `SVERIGE_PERSONNUMMER_CHARACTERS` |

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
2. the code in `src/sverige_personnummer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` component documentation.
