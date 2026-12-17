# Spec: Birth Number / 11-digit Personal ID (Norway) — C

- **Package**: `norge-fodselsnummer-with-c`
- **Source**: [`src/norge_fodselsnummer.c`](../src/norge_fodselsnummer.c)
- **Status**: implemented
- **Twin**: the Rust crate `norge-fodselsnummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `norge-fodselsnummer` components and validator; [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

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

### `size_t norge_fodselsnummer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `01010750160` | `01010750160` |

## Contract

### `norge_fodselsnummer_result norge_fodselsnummer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.
- The rules are tried in this order and the first broken is returned:

1. `NORGE_FODSELSNUMMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NORGE_FODSELSNUMMER_LENGTH`: too few or too many characters once separators are removed.
3. `NORGE_FODSELSNUMMER_DATE`: the embedded date of birth is not a real calendar date.
4. `NORGE_FODSELSNUMMER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `NORGE_FODSELSNUMMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `NORGE_FODSELSNUMMER_OK`, `Err(Error::K)` ↔ `NORGE_FODSELSNUMMER_K`).

- `norge_fodselsnummer_validate` returns `NORGE_FODSELSNUMMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `NORGE_FODSELSNUMMER_CHARACTERS`.
- `norge_fodselsnummer_is_valid(x)` is true exactly when `norge_fodselsnummer_validate(x)` is `NORGE_FODSELSNUMMER_OK`.
- `norge_fodselsnummer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `norge_fodselsnummer_parse(x, &v)` returns what `norge_fodselsnummer_validate(x)` returns; on `NORGE_FODSELSNUMMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `norge_fodselsnummer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NORGE_FODSELSNUMMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `NORGE_FODSELSNUMMER_LENGTH` | `the wrong number of characters` | yes |
| `NORGE_FODSELSNUMMER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `NORGE_FODSELSNUMMER_DATE` | `an embedded date that is not a real calendar date` | yes |
| `NORGE_FODSELSNUMMER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `01010750160` | `NORGE_FODSELSNUMMER_OK` |
| `0101851000` | `NORGE_FODSELSNUMMER_LENGTH` |
| `0101851000x` | `NORGE_FODSELSNUMMER_CHARACTERS` |
| `81010750160` | `NORGE_FODSELSNUMMER_DATE` |
| `11010750160` | `NORGE_FODSELSNUMMER_CHECKSUM` |
| `§1010750160` | `NORGE_FODSELSNUMMER_CHARACTERS` |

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
2. the code in `src/norge_fodselsnummer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` component documentation.
