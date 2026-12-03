# Spec: Personal Identification Number of an Individual (PINFL) (Uzbekistan) — C

- **Package**: `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-c`
- **Source**: [`src/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.c`](../src/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.c)
- **Status**: implemented
- **Twin**: the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` components and validator; [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston) |
| ISO 3166 code | `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Check digit | none published |

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

Where a person finds it: Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Normalization

### `size_t ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `31234567890123` | `31234567890123` |

## Contract

### `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.
- The rules are tried in this order and the first broken is returned:

1. `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH`: too few or too many characters once separators are removed.
3. `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK`, `Err(Error::K)` ↔ `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_K`).

- `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate` returns `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK` (zero) or exactly one of the five error kinds; `NULL` gives `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS`.
- `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid(x)` is true exactly when `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(x)` is `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK`.
- `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_parse(x, &v)` returns what `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(x)` returns; on `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH` | `the wrong number of characters` | yes |
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHECKSUM` | `the check digit or check letter does not match` | no |
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_DATE` | `an embedded date that is not a real calendar date` | no |
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `31234567890123` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK` |
| `3123456789012` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH` |
| `01234567890123` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE` |
| `§1234567890123` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS` |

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
2. the code in `src/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` component documentation.
