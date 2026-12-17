# Spec: French Social Security Number (NIR) (France) — C

- **Package**: `france-numero-d-identification-au-repertoire-with-c`
- **Source**: [`src/france_numero_d_identification_au_repertoire.c`](../src/france_numero_d_identification_au_repertoire.c)
- **Status**: implemented
- **Twin**: the Rust crate `france-numero-d-identification-au-repertoire`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `france-numero-d-identification-au-repertoire` components and validator; [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | France |
| ISO 3166 code | `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes |

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

Where a person finds it: Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Normalization

### `size_t france_numero_d_identification_au_repertoire_compact(const char *value, char *out, size_t out_size)`

- The identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `2 55 08 14 168 025 38` | `255081416802538` |

## Contract

### `france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.
- The rules are tried in this order and the first broken is returned:

1. `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH`: too few or too many characters once separators are removed.
3. `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK`, `Err(Error::K)` ↔ `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_K`).

- `france_numero_d_identification_au_repertoire_validate` returns `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK` (zero) or exactly one of the five error kinds; `NULL` gives `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS`.
- `france_numero_d_identification_au_repertoire_is_valid(x)` is true exactly when `france_numero_d_identification_au_repertoire_validate(x)` is `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK`.
- `france_numero_d_identification_au_repertoire_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `france_numero_d_identification_au_repertoire_parse(x, &v)` returns what `france_numero_d_identification_au_repertoire_validate(x)` returns; on `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `france_numero_d_identification_au_repertoire_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH` | `the wrong number of characters` | yes |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_DATE` | `an embedded date that is not a real calendar date` | no |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK` |
| `185072C12345600` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` |
| `1850775123456` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH` |
| `1850775123456x1` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` |
| `A55081416802538` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE` |
| `055081416802538` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM` |
| `§ 55 08 14 168 025 38` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` |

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
2. the code in `src/france_numero_d_identification_au_repertoire.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` component documentation.
