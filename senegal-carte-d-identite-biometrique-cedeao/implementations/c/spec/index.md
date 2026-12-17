# Spec: ECOWAS Biometric Identity Card Number (Senegal) — C

- **Package**: `senegal-carte-d-identite-biometrique-cedeao-with-c`
- **Source**: [`src/senegal_carte_d_identite_biometrique_cedeao.c`](../src/senegal_carte_d_identite_biometrique_cedeao.c)
- **Status**: implemented
- **Twin**: the Rust crate `senegal-carte-d-identite-biometrique-cedeao`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `senegal-carte-d-identite-biometrique-cedeao` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Senegal (Sénégal) |
| ISO 3166 code | `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published |

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

Where a person finds it: Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Normalization

### `size_t senegal_carte_d_identite_biometrique_cedeao_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1 01 19800115 12345 6` | `10119800115123456` |

## Contract

### `senegal_carte_d_identite_biometrique_cedeao_result senegal_carte_d_identite_biometrique_cedeao_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH`: too few or too many characters once separators are removed.
3. `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK`, `Err(Error::K)` ↔ `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_K`).

- `senegal_carte_d_identite_biometrique_cedeao_validate` returns `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS`.
- `senegal_carte_d_identite_biometrique_cedeao_is_valid(x)` is true exactly when `senegal_carte_d_identite_biometrique_cedeao_validate(x)` is `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK`.
- `senegal_carte_d_identite_biometrique_cedeao_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `senegal_carte_d_identite_biometrique_cedeao_parse(x, &v)` returns what `senegal_carte_d_identite_biometrique_cedeao_validate(x)` returns; on `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `senegal_carte_d_identite_biometrique_cedeao_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH` | `the wrong number of characters` | yes |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHECKSUM` | `the check digit or check letter does not match` | no |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE` | `an embedded date that is not a real calendar date` | yes |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` |
| `1011980011512345` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH` |
| `30119800115123456` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE` |
| `10119800230123456` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE` |
| `21420000229000011` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` |
| `§ 01 19800115 12345 6` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS` |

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
2. the code in `src/senegal_carte_d_identite_biometrique_cedeao.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` component documentation.
