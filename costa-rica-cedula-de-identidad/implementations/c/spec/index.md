# Spec: Identity Card Number (Costa Rica) — C

- **Package**: `costa-rica-cedula-de-identidad-with-c`
- **Source**: [`src/costa_rica_cedula_de_identidad.c`](../src/costa_rica_cedula_de_identidad.c)
- **Status**: implemented
- **Twin**: the Rust crate `costa-rica-cedula-de-identidad`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `costa-rica-cedula-de-identidad` components and validator; [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Costa Rica |
| ISO 3166 code | `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published |

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

Where a person finds it: Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

## Format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Normalization

### `size_t costa_rica_cedula_de_identidad_compact(const char *value, char *out, size_t out_size)`

- The identifier as the validator reads it: separators removed (keeps nothing but digits; the written form P-TTTT-AAAA is checked part by part); nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1-0613-0584` | `106130584` |
| `1-613-584` | `106130584` |

## Contract

### `costa_rica_cedula_de_identidad_result costa_rica_cedula_de_identidad_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH`: too few or too many characters once separators are removed.
3. `COSTA_RICA_CEDULA_DE_IDENTIDAD_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK`, `Err(Error::K)` ↔ `COSTA_RICA_CEDULA_DE_IDENTIDAD_K`).

- `costa_rica_cedula_de_identidad_validate` returns `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK` (zero) or exactly one of the five error kinds; `NULL` gives `COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS`.
- `costa_rica_cedula_de_identidad_is_valid(x)` is true exactly when `costa_rica_cedula_de_identidad_validate(x)` is `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK`.
- `costa_rica_cedula_de_identidad_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `costa_rica_cedula_de_identidad_parse(x, &v)` returns what `costa_rica_cedula_de_identidad_validate(x)` returns; on `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `costa_rica_cedula_de_identidad_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH` | `the wrong number of characters` | yes |
| `COSTA_RICA_CEDULA_DE_IDENTIDAD_CHECKSUM` | `the check digit or check letter does not match` | no |
| `COSTA_RICA_CEDULA_DE_IDENTIDAD_DATE` | `an embedded date that is not a real calendar date` | no |
| `COSTA_RICA_CEDULA_DE_IDENTIDAD_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1-0613-0584` | `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK` |
| `1-613-584` | `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK` |
| `0106130584` | `COSTA_RICA_CEDULA_DE_IDENTIDAD_OK` |
| `0006130584` | `COSTA_RICA_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `10613058` | `COSTA_RICA_CEDULA_DE_IDENTIDAD_LENGTH` |
| `§-0613-0584` | `COSTA_RICA_CEDULA_DE_IDENTIDAD_CHARACTERS` |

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
2. the code in `src/costa_rica_cedula_de_identidad.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` component documentation.
