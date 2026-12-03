# Spec: National Identity Document (DNI) (Peru) — C

- **Package**: `peru-documento-nacional-de-identidad-with-c`
- **Source**: [`src/peru_documento_nacional_de_identidad.c`](../src/peru_documento_nacional_de_identidad.c)
- **Status**: implemented
- **Twin**: the Rust crate `peru-documento-nacional-de-identidad`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `peru-documento-nacional-de-identidad` components and validator; [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Peru (Perú) |
| ISO 3166 code | `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes |

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

Where a person finds it: Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Normalization

### `size_t peru_documento_nacional_de_identidad_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `10117410-2` | `101174102` |
| `10117410-G` | `10117410G` |
| `10117410-3` | `101174103` |

## Contract

### `peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.
- The rules are tried in this order and the first broken is returned:

1. `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH`: too few or too many characters once separators are removed.
3. `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK`, `Err(Error::K)` ↔ `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_K`).

- `peru_documento_nacional_de_identidad_validate` returns `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` (zero) or exactly one of the five error kinds; `NULL` gives `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS`.
- `peru_documento_nacional_de_identidad_is_valid(x)` is true exactly when `peru_documento_nacional_de_identidad_validate(x)` is `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK`.
- `peru_documento_nacional_de_identidad_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `peru_documento_nacional_de_identidad_parse(x, &v)` returns what `peru_documento_nacional_de_identidad_validate(x)` returns; on `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `peru_documento_nacional_de_identidad_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH` | `the wrong number of characters` | yes |
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_DATE` | `an embedded date that is not a real calendar date` | no |
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `10117410-2` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` |
| `10117410` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` |
| `10117410-G` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` |
| `10117410-3` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM` |
| `1011741020` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH` |
| `§0117410-2` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS` |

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
2. the code in `src/peru_documento_nacional_de_identidad.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` component documentation.
