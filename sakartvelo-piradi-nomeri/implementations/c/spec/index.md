# Spec: Personal Number (Georgia) — C

- **Package**: `sakartvelo-piradi-nomeri-with-c`
- **Source**: [`src/sakartvelo_piradi_nomeri.c`](../src/sakartvelo_piradi_nomeri.c)
- **Status**: implemented
- **Twin**: the Rust crate `sakartvelo-piradi-nomeri`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `sakartvelo-piradi-nomeri` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)) |
| ISO 3166 code | `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published |

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

Where a person finds it: Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Normalization

### `size_t sakartvelo_piradi_nomeri_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `01001012345` | `01001012345` |

## Contract

### `sakartvelo_piradi_nomeri_result sakartvelo_piradi_nomeri_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.
- The rules are tried in this order and the first broken is returned:

1. `SAKARTVELO_PIRADI_NOMERI_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SAKARTVELO_PIRADI_NOMERI_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SAKARTVELO_PIRADI_NOMERI_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SAKARTVELO_PIRADI_NOMERI_OK`, `Err(Error::K)` ↔ `SAKARTVELO_PIRADI_NOMERI_K`).

- `sakartvelo_piradi_nomeri_validate` returns `SAKARTVELO_PIRADI_NOMERI_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SAKARTVELO_PIRADI_NOMERI_CHARACTERS`.
- `sakartvelo_piradi_nomeri_is_valid(x)` is true exactly when `sakartvelo_piradi_nomeri_validate(x)` is `SAKARTVELO_PIRADI_NOMERI_OK`.
- `sakartvelo_piradi_nomeri_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `sakartvelo_piradi_nomeri_parse(x, &v)` returns what `sakartvelo_piradi_nomeri_validate(x)` returns; on `SAKARTVELO_PIRADI_NOMERI_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `sakartvelo_piradi_nomeri_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SAKARTVELO_PIRADI_NOMERI_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SAKARTVELO_PIRADI_NOMERI_LENGTH` | `the wrong number of characters` | yes |
| `SAKARTVELO_PIRADI_NOMERI_CHECKSUM` | `the check digit or check letter does not match` | no |
| `SAKARTVELO_PIRADI_NOMERI_DATE` | `an embedded date that is not a real calendar date` | no |
| `SAKARTVELO_PIRADI_NOMERI_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `01001012345` | `SAKARTVELO_PIRADI_NOMERI_OK` |
| `0100101234` | `SAKARTVELO_PIRADI_NOMERI_LENGTH` |
| `§1001012345` | `SAKARTVELO_PIRADI_NOMERI_CHARACTERS` |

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
2. the code in `src/sakartvelo_piradi_nomeri.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` component documentation.
