# Spec: Unique Identification Code (CUI) (Guatemala) — C

- **Package**: `guatemala-codigo-unico-de-identificacion-with-c`
- **Source**: [`src/guatemala_codigo_unico_de_identificacion.c`](../src/guatemala_codigo_unico_de_identificacion.c)
- **Status**: implemented
- **Twin**: the Rust crate `guatemala-codigo-unico-de-identificacion`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `guatemala-codigo-unico-de-identificacion` components and validator; [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Guatemala |
| ISO 3166 code | `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Check digit | none published |

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

Where a person finds it: Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

## Format

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

## Normalization

### `size_t guatemala_codigo_unico_de_identificacion_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `2643 13860 0101` | `2643138600101` |

## Contract

### `guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.
- The rules are tried in this order and the first broken is returned:

1. `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH`: too few or too many characters once separators are removed.
3. `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK`, `Err(Error::K)` ↔ `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_K`).

- `guatemala_codigo_unico_de_identificacion_validate` returns `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` (zero) or exactly one of the five error kinds; `NULL` gives `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS`.
- `guatemala_codigo_unico_de_identificacion_is_valid(x)` is true exactly when `guatemala_codigo_unico_de_identificacion_validate(x)` is `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK`.
- `guatemala_codigo_unico_de_identificacion_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `guatemala_codigo_unico_de_identificacion_parse(x, &v)` returns what `guatemala_codigo_unico_de_identificacion_validate(x)` returns; on `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `guatemala_codigo_unico_de_identificacion_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH` | `the wrong number of characters` | yes |
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHECKSUM` | `the check digit or check letter does not match` | no |
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_DATE` | `an embedded date that is not a real calendar date` | no |
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `2643 13860 0101` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` |
| `2643138602301` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE` |
| `2643138600118` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE` |
| `2643138600117` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` |
| `264313860010` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH` |
| `§643 13860 0101` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS` |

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
2. the code in `src/guatemala_codigo_unico_de_identificacion.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` component documentation.
