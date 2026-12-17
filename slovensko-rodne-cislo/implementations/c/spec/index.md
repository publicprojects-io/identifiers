# Spec: Birth Number / Personal Number (Slovakia) — C

- **Package**: `slovensko-rodne-cislo-with-c`
- **Source**: [`src/slovensko_rodne_cislo.c`](../src/slovensko_rodne_cislo.c)
- **Status**: implemented
- **Twin**: the Rust crate `slovensko-rodne-cislo`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `slovensko-rodne-cislo` components and validator; [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Slovakia (Slovensko) |
| ISO 3166 code | `SK` |
| Identifier | Birth Number / Personal Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes |

Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number distinguishing persons born on the same date, and X is a check digit such that the entire number is divisible by 11.

Where a person finds it: Birth certificate (rodný list), national ID card (občiansky preukaz), driving licence, and other personal documents.

## Format

10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check digit and the whole number is divisible by 11.

## Normalization

### `size_t slovensko_rodne_cislo_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `736028/5163` | `7360285163` |
| `710319/2745` | `7103192745` |
| `535319/123` | `535319123` |
| `710319/2746` | `7103192746` |
| `711319/2745` | `7113192745` |
| `710319/123` | `710319123` |
| `530101/123` | `530101123` |
| `540101/123` | `540101123` |
| `047101/0012` | `0471010012` |
| `800101/0040` | `8001010040` |
| `010229/0016` | `0102290016` |
| `736028/5164` | `7360285164` |

## Contract

### `slovensko_rodne_cislo_result slovensko_rodne_cislo_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
- The rules are tried in this order and the first broken is returned:

1. `SLOVENSKO_RODNE_CISLO_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SLOVENSKO_RODNE_CISLO_LENGTH`: too few or too many characters once separators are removed.
3. `SLOVENSKO_RODNE_CISLO_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SLOVENSKO_RODNE_CISLO_DATE`: the embedded date of birth is not a real calendar date.
5. `SLOVENSKO_RODNE_CISLO_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SLOVENSKO_RODNE_CISLO_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SLOVENSKO_RODNE_CISLO_OK`, `Err(Error::K)` ↔ `SLOVENSKO_RODNE_CISLO_K`).

- `slovensko_rodne_cislo_validate` returns `SLOVENSKO_RODNE_CISLO_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SLOVENSKO_RODNE_CISLO_CHARACTERS`.
- `slovensko_rodne_cislo_is_valid(x)` is true exactly when `slovensko_rodne_cislo_validate(x)` is `SLOVENSKO_RODNE_CISLO_OK`.
- `slovensko_rodne_cislo_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `slovensko_rodne_cislo_parse(x, &v)` returns what `slovensko_rodne_cislo_validate(x)` returns; on `SLOVENSKO_RODNE_CISLO_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `slovensko_rodne_cislo_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SLOVENSKO_RODNE_CISLO_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SLOVENSKO_RODNE_CISLO_LENGTH` | `the wrong number of characters` | yes |
| `SLOVENSKO_RODNE_CISLO_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `SLOVENSKO_RODNE_CISLO_DATE` | `an embedded date that is not a real calendar date` | yes |
| `SLOVENSKO_RODNE_CISLO_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `736028/5163` | `SLOVENSKO_RODNE_CISLO_OK` |
| `710319/2745` | `SLOVENSKO_RODNE_CISLO_OK` |
| `535319/123` | `SLOVENSKO_RODNE_CISLO_OK` |
| `710319/2746` | `SLOVENSKO_RODNE_CISLO_CHECKSUM` |
| `711319/2745` | `SLOVENSKO_RODNE_CISLO_DATE` |
| `710319/123` | `SLOVENSKO_RODNE_CISLO_STRUCTURE` |
| `71031927` | `SLOVENSKO_RODNE_CISLO_LENGTH` |
| `530101/123` | `SLOVENSKO_RODNE_CISLO_OK` |
| `540101/123` | `SLOVENSKO_RODNE_CISLO_STRUCTURE` |
| `047101/0012` | `SLOVENSKO_RODNE_CISLO_OK` |
| `800101/0040` | `SLOVENSKO_RODNE_CISLO_OK` |
| `010229/0016` | `SLOVENSKO_RODNE_CISLO_DATE` |
| `736028/5164` | `SLOVENSKO_RODNE_CISLO_CHECKSUM` |
| `§36028/5163` | `SLOVENSKO_RODNE_CISLO_CHARACTERS` |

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
2. the code in `src/slovensko_rodne_cislo.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)
- Lily Design System `slovensko-rodne-cislo-input` and `slovensko-rodne-cislo-view` component documentation.
