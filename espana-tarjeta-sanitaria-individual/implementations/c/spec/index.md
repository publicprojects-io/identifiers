# Spec: Individual Health Card (TSI) (Spain) — C

- **Package**: `espana-tarjeta-sanitaria-individual-with-c`
- **Source**: [`src/espana_tarjeta_sanitaria_individual.c`](../src/espana_tarjeta_sanitaria_individual.c)
- **Status**: implemented
- **Twin**: the Rust crate `espana-tarjeta-sanitaria-individual`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `espana-tarjeta-sanitaria-individual` components and validator; [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Spain (España) |
| ISO 3166 code | `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
| Check digit | none published |

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

Where a person finds it: Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

## Format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Normalization

### `size_t espana_tarjeta_sanitaria_individual_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `BBBB12345678` | `BBBB12345678` |

## Contract

### `espana_tarjeta_sanitaria_individual_result espana_tarjeta_sanitaria_individual_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.
- The rules are tried in this order and the first broken is returned:

1. `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK`, `Err(Error::K)` ↔ `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_K`).

- `espana_tarjeta_sanitaria_individual_validate` returns `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS`.
- `espana_tarjeta_sanitaria_individual_is_valid(x)` is true exactly when `espana_tarjeta_sanitaria_individual_validate(x)` is `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK`.
- `espana_tarjeta_sanitaria_individual_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `espana_tarjeta_sanitaria_individual_parse(x, &v)` returns what `espana_tarjeta_sanitaria_individual_validate(x)` returns; on `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `espana_tarjeta_sanitaria_individual_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH` | `the wrong number of characters` | yes |
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHECKSUM` | `the check digit or check letter does not match` | no |
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_DATE` | `an embedded date that is not a real calendar date` | no |
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `BBBB12345678` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK` |
| `00000000000000000000` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH` |
| `§BBB12345678` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS` |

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
2. the code in `src/espana_tarjeta_sanitaria_individual.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)
- Lily Design System `espana-tarjeta-sanitaria-individual-input` and `espana-tarjeta-sanitaria-individual-view` component documentation.
