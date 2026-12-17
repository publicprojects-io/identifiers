# Spec: Unique Labour Identification Code (CUIL) (Argentina) — C

- **Package**: `argentina-codigo-unico-de-identificacion-laboral-with-c`
- **Source**: [`src/argentina_codigo_unico_de_identificacion_laboral.c`](../src/argentina_codigo_unico_de_identificacion_laboral.c)
- **Status**: implemented
- **Twin**: the Rust crate `argentina-codigo-unico-de-identificacion-laboral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `argentina-codigo-unico-de-identificacion-laboral` components and validator; [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Argentina |
| ISO 3166 code | `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes |

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

Where a person finds it: Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Normalization

### `size_t argentina_codigo_unico_de_identificacion_laboral_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `20-12345678-6` | `20123456786` |

## Contract

### `argentina_codigo_unico_de_identificacion_laboral_result argentina_codigo_unico_de_identificacion_laboral_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH`: too few or too many characters once separators are removed.
3. `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK`, `Err(Error::K)` ↔ `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_K`).

- `argentina_codigo_unico_de_identificacion_laboral_validate` returns `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS`.
- `argentina_codigo_unico_de_identificacion_laboral_is_valid(x)` is true exactly when `argentina_codigo_unico_de_identificacion_laboral_validate(x)` is `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK`.
- `argentina_codigo_unico_de_identificacion_laboral_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `argentina_codigo_unico_de_identificacion_laboral_parse(x, &v)` returns what `argentina_codigo_unico_de_identificacion_laboral_validate(x)` returns; on `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `argentina_codigo_unico_de_identificacion_laboral_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH` | `the wrong number of characters` | yes |
| `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_DATE` | `an embedded date that is not a real calendar date` | no |
| `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `20-12345678-6` | `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_OK` |
| `2012345678` | `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_LENGTH` |
| `00123456786` | `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_STRUCTURE` |
| `30123456786` | `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHECKSUM` |
| `§0-12345678-6` | `ARGENTINA_CODIGO_UNICO_DE_IDENTIFICACION_LABORAL_CHARACTERS` |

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
2. the code in `src/argentina_codigo_unico_de_identificacion_laboral.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` component documentation.
