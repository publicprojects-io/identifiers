# Spec: Tax Identification Number (Spain) — C

- **Package**: `espana-codigo-de-identificacion-fiscal-with-c`
- **Source**: [`src/espana_codigo_de_identificacion_fiscal.c`](../src/espana_codigo_de_identificacion_fiscal.c)
- **Status**: implemented
- **Twin**: the Rust crate `espana-codigo-de-identificacion-fiscal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `espana-codigo-de-identificacion-fiscal` components and validator; [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Spain (España) |
| ISO 3166 code | `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes |

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

Where a person finds it: Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Normalization

### `size_t espana_codigo_de_identificacion_fiscal_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12345678Z` | `12345678Z` |

## Contract

### `espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.
- The rules are tried in this order and the first broken is returned:

1. `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH`: too few or too many characters once separators are removed.
3. `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK`, `Err(Error::K)` ↔ `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_K`).

- `espana_codigo_de_identificacion_fiscal_validate` returns `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS`.
- `espana_codigo_de_identificacion_fiscal_is_valid(x)` is true exactly when `espana_codigo_de_identificacion_fiscal_validate(x)` is `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK`.
- `espana_codigo_de_identificacion_fiscal_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `espana_codigo_de_identificacion_fiscal_parse(x, &v)` returns what `espana_codigo_de_identificacion_fiscal_validate(x)` returns; on `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `espana_codigo_de_identificacion_fiscal_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH` | `the wrong number of characters` | yes |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_DATE` | `an embedded date that is not a real calendar date` | no |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `00000000T` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `00000022E` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `12345678A` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` |
| `12345678U` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` |
| `1234567Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH` |
| `12345678z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` |
| `X2345678Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE` |
| `99111222J` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `99111222M` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` |
| `§2345678Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` |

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
2. the code in `src/espana_codigo_de_identificacion_fiscal.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` component documentation.
