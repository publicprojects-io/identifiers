# Spec: Individual Health Identifier (IHI) (Eire) — C

- **Package**: `eire-individual-health-identifier-with-c`
- **Source**: [`src/eire_individual_health_identifier.c`](../src/eire_individual_health_identifier.c)
- **Status**: implemented
- **Twin**: the Rust crate `eire-individual-health-identifier`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `eire-individual-health-identifier` components and validator; [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Eire (Éire / Eire) |
| ISO 3166 code | `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published |

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

Where a person finds it: HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Normalization

### `size_t eire_individual_health_identifier_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1234567890` | `1234567890` |

## Contract

### `eire_individual_health_identifier_result eire_individual_health_identifier_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits. The Health Service Executive does not publish a check algorithm.
- The rules are tried in this order and the first broken is returned:

1. `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK`, `Err(Error::K)` ↔ `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_K`).

- `eire_individual_health_identifier_validate` returns `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS`.
- `eire_individual_health_identifier_is_valid(x)` is true exactly when `eire_individual_health_identifier_validate(x)` is `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK`.
- `eire_individual_health_identifier_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `eire_individual_health_identifier_parse(x, &v)` returns what `eire_individual_health_identifier_validate(x)` returns; on `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `eire_individual_health_identifier_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH` | `the wrong number of characters` | yes |
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_DATE` | `an embedded date that is not a real calendar date` | no |
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234567890` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK` |
| `123456789` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH` |
| `§234567890` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS` |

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
2. the code in `src/eire_individual_health_identifier.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` component documentation.
