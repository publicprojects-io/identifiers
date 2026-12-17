# Spec: Unique Population Registry Code (CURP) (Mexico) — C

- **Package**: `mexico-clave-unica-de-registro-de-poblacion-with-c`
- **Source**: [`src/mexico_clave_unica_de_registro_de_poblacion.c`](../src/mexico_clave_unica_de_registro_de_poblacion.c)
- **Status**: implemented
- **Twin**: the Rust crate `mexico-clave-unica-de-registro-de-poblacion`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `mexico-clave-unica-de-registro-de-poblacion` components and validator; [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Mexico (México) |
| ISO 3166 code | `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes |

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

Where a person finds it: Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Normalization

### `size_t mexico_clave_unica_de_registro_de_poblacion_compact(const char *value, char *out, size_t out_size)`

- The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `GODE561231HDFRRN00` | `GODE561231HDFRRN00` |

## Contract

### `mexico_clave_unica_de_registro_de_poblacion_result mexico_clave_unica_de_registro_de_poblacion_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH`: too few or too many characters once separators are removed.
3. `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE`: the embedded date of birth is not a real calendar date.
5. `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK`, `Err(Error::K)` ↔ `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_K`).

- `mexico_clave_unica_de_registro_de_poblacion_validate` returns `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` (zero) or exactly one of the five error kinds; `NULL` gives `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS`.
- `mexico_clave_unica_de_registro_de_poblacion_is_valid(x)` is true exactly when `mexico_clave_unica_de_registro_de_poblacion_validate(x)` is `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK`.
- `mexico_clave_unica_de_registro_de_poblacion_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `mexico_clave_unica_de_registro_de_poblacion_parse(x, &v)` returns what `mexico_clave_unica_de_registro_de_poblacion_validate(x)` returns; on `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `mexico_clave_unica_de_registro_de_poblacion_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH` | `the wrong number of characters` | yes |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE` | `an embedded date that is not a real calendar date` | yes |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` |
| `HEGG560427MVZRRL04` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` |
| `GODE561231HDFRRN0` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH` |
| `0ODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` |
| `GODE560231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE` |
| `AODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM` |
| `GODE560229XDFRRN04` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` |
| `GODE561231ÑDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` |
| `GODE561231ZDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` |
| `§ODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS` |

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
2. the code in `src/mexico_clave_unica_de_registro_de_poblacion.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` component documentation.
