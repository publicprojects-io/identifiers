# Spec: Unique Master Citizen Number (EMŠO) (Slovenia) — C

- **Package**: `slovenija-emso-with-c`
- **Source**: [`src/slovenija_emso.c`](../src/slovenija_emso.c)
- **Status**: implemented
- **Twin**: the Rust crate `slovenija-emso`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `slovenija-emso` components and validator; [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Slovenia (Slovenija) |
| ISO 3166 code | `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes |

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

Where a person finds it: Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Normalization

### `size_t slovenija_emso_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `0101006500006` | `0101006500006` |

## Contract

### `slovenija_emso_result slovenija_emso_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `SLOVENIJA_EMSO_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SLOVENIJA_EMSO_LENGTH`: too few or too many characters once separators are removed.
3. `SLOVENIJA_EMSO_DATE`: the embedded date of birth is not a real calendar date.
4. `SLOVENIJA_EMSO_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SLOVENIJA_EMSO_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SLOVENIJA_EMSO_OK`, `Err(Error::K)` ↔ `SLOVENIJA_EMSO_K`).

- `slovenija_emso_validate` returns `SLOVENIJA_EMSO_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SLOVENIJA_EMSO_CHARACTERS`.
- `slovenija_emso_is_valid(x)` is true exactly when `slovenija_emso_validate(x)` is `SLOVENIJA_EMSO_OK`.
- `slovenija_emso_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `slovenija_emso_parse(x, &v)` returns what `slovenija_emso_validate(x)` returns; on `SLOVENIJA_EMSO_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `slovenija_emso_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SLOVENIJA_EMSO_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SLOVENIJA_EMSO_LENGTH` | `the wrong number of characters` | yes |
| `SLOVENIJA_EMSO_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `SLOVENIJA_EMSO_DATE` | `an embedded date that is not a real calendar date` | yes |
| `SLOVENIJA_EMSO_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `0101006500006` | `SLOVENIJA_EMSO_OK` |
| `0101006500007` | `SLOVENIJA_EMSO_CHECKSUM` |
| `3102006500006` | `SLOVENIJA_EMSO_DATE` |
| `010100650000` | `SLOVENIJA_EMSO_LENGTH` |
| `010100650000x` | `SLOVENIJA_EMSO_CHARACTERS` |
| `2902000500004` | `SLOVENIJA_EMSO_OK` |
| `0101006500030` | `SLOVENIJA_EMSO_OK` |
| `0101006500090` | `SLOVENIJA_EMSO_CHECKSUM` |
| `2902900500004` | `SLOVENIJA_EMSO_DATE` |
| `§101006500006` | `SLOVENIJA_EMSO_CHARACTERS` |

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
2. the code in `src/slovenija_emso.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` component documentation.
