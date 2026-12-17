# Spec: Identity Card Number (Ecuador) — C

- **Package**: `ecuador-cedula-de-identidad-with-c`
- **Source**: [`src/ecuador_cedula_de_identidad.c`](../src/ecuador_cedula_de_identidad.c)
- **Status**: implemented
- **Twin**: the Rust crate `ecuador-cedula-de-identidad`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `ecuador-cedula-de-identidad` components and validator; [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Ecuador |
| ISO 3166 code | `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes |

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

Where a person finds it: Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Normalization

### `size_t ecuador_cedula_de_identidad_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1710034065` | `1710034065` |

## Contract

### `ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.
- The rules are tried in this order and the first broken is returned:

1. `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH`: too few or too many characters once separators are removed.
3. `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ECUADOR_CEDULA_DE_IDENTIDAD_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ECUADOR_CEDULA_DE_IDENTIDAD_OK`, `Err(Error::K)` ↔ `ECUADOR_CEDULA_DE_IDENTIDAD_K`).

- `ecuador_cedula_de_identidad_validate` returns `ECUADOR_CEDULA_DE_IDENTIDAD_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS`.
- `ecuador_cedula_de_identidad_is_valid(x)` is true exactly when `ecuador_cedula_de_identidad_validate(x)` is `ECUADOR_CEDULA_DE_IDENTIDAD_OK`.
- `ecuador_cedula_de_identidad_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `ecuador_cedula_de_identidad_parse(x, &v)` returns what `ecuador_cedula_de_identidad_validate(x)` returns; on `ECUADOR_CEDULA_DE_IDENTIDAD_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `ecuador_cedula_de_identidad_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH` | `the wrong number of characters` | yes |
| `ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ECUADOR_CEDULA_DE_IDENTIDAD_DATE` | `an embedded date that is not a real calendar date` | no |
| `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1710034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_OK` |
| `1710034066` | `ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM` |
| `9910034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `1760034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `171003406` | `ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH` |
| `171003406x` | `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` |
| `3010034068` | `ECUADOR_CEDULA_DE_IDENTIDAD_OK` |
| `2510034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `§710034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` |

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
2. the code in `src/ecuador_cedula_de_identidad.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` component documentation.
