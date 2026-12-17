# Spec: Citizenship Card Number (Colombia) — C

- **Package**: `colombia-cedula-de-ciudadania-with-c`
- **Source**: [`src/colombia_cedula_de_ciudadania.c`](../src/colombia_cedula_de_ciudadania.c)
- **Status**: implemented
- **Twin**: the Rust crate `colombia-cedula-de-ciudadania`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `colombia-cedula-de-ciudadania` components and validator; [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Colombia |
| ISO 3166 code | `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published |

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

Where a person finds it: Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Normalization

### `size_t colombia_cedula_de_ciudadania_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1.020.304.050` | `1020304050` |

## Contract

### `colombia_cedula_de_ciudadania_result colombia_cedula_de_ciudadania_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Six to ten digits, usually written with dots as thousands separators. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `COLOMBIA_CEDULA_DE_CIUDADANIA_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `COLOMBIA_CEDULA_DE_CIUDADANIA_OK`, `Err(Error::K)` ↔ `COLOMBIA_CEDULA_DE_CIUDADANIA_K`).

- `colombia_cedula_de_ciudadania_validate` returns `COLOMBIA_CEDULA_DE_CIUDADANIA_OK` (zero) or exactly one of the five error kinds; `NULL` gives `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS`.
- `colombia_cedula_de_ciudadania_is_valid(x)` is true exactly when `colombia_cedula_de_ciudadania_validate(x)` is `COLOMBIA_CEDULA_DE_CIUDADANIA_OK`.
- `colombia_cedula_de_ciudadania_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `colombia_cedula_de_ciudadania_parse(x, &v)` returns what `colombia_cedula_de_ciudadania_validate(x)` returns; on `COLOMBIA_CEDULA_DE_CIUDADANIA_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `colombia_cedula_de_ciudadania_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH` | `the wrong number of characters` | yes |
| `COLOMBIA_CEDULA_DE_CIUDADANIA_CHECKSUM` | `the check digit or check letter does not match` | no |
| `COLOMBIA_CEDULA_DE_CIUDADANIA_DATE` | `an embedded date that is not a real calendar date` | no |
| `COLOMBIA_CEDULA_DE_CIUDADANIA_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1.020.304.050` | `COLOMBIA_CEDULA_DE_CIUDADANIA_OK` |
| `10203040500` | `COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH` |
| `§.020.304.050` | `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS` |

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
2. the code in `src/colombia_cedula_de_ciudadania.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` component documentation.
