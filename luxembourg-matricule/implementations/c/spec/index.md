# Spec: National Identification Number (Matricule) (Luxembourg) — C

- **Package**: `luxembourg-matricule-with-c`
- **Source**: [`src/luxembourg_matricule.c`](../src/luxembourg_matricule.c)
- **Status**: implemented
- **Twin**: the Rust crate `luxembourg-matricule`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `luxembourg-matricule` components and validator; [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Luxembourg |
| ISO 3166 code | `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes |

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

Where a person finds it: Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Normalization

### `size_t luxembourg_matricule_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1893 1201 05732` | `1893120105732` |

## Contract

### `luxembourg_matricule_result luxembourg_matricule_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.
- The rules are tried in this order and the first broken is returned:

1. `LUXEMBOURG_MATRICULE_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LUXEMBOURG_MATRICULE_LENGTH`: too few or too many characters once separators are removed.
3. `LUXEMBOURG_MATRICULE_DATE`: the embedded date of birth is not a real calendar date.
4. `LUXEMBOURG_MATRICULE_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `LUXEMBOURG_MATRICULE_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `LUXEMBOURG_MATRICULE_OK`, `Err(Error::K)` ↔ `LUXEMBOURG_MATRICULE_K`).

- `luxembourg_matricule_validate` returns `LUXEMBOURG_MATRICULE_OK` (zero) or exactly one of the five error kinds; `NULL` gives `LUXEMBOURG_MATRICULE_CHARACTERS`.
- `luxembourg_matricule_is_valid(x)` is true exactly when `luxembourg_matricule_validate(x)` is `LUXEMBOURG_MATRICULE_OK`.
- `luxembourg_matricule_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `luxembourg_matricule_parse(x, &v)` returns what `luxembourg_matricule_validate(x)` returns; on `LUXEMBOURG_MATRICULE_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `luxembourg_matricule_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LUXEMBOURG_MATRICULE_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `LUXEMBOURG_MATRICULE_LENGTH` | `the wrong number of characters` | yes |
| `LUXEMBOURG_MATRICULE_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `LUXEMBOURG_MATRICULE_DATE` | `an embedded date that is not a real calendar date` | yes |
| `LUXEMBOURG_MATRICULE_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1893 1201 05732` | `LUXEMBOURG_MATRICULE_OK` |
| `1893120105742` | `LUXEMBOURG_MATRICULE_CHECKSUM` |
| `1893120105733` | `LUXEMBOURG_MATRICULE_CHECKSUM` |
| `1893130105732` | `LUXEMBOURG_MATRICULE_DATE` |
| `189312010573` | `LUXEMBOURG_MATRICULE_LENGTH` |
| `§893 1201 05732` | `LUXEMBOURG_MATRICULE_CHARACTERS` |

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
2. the code in `src/luxembourg_matricule.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` component documentation.
