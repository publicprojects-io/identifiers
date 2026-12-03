# Spec: Individual Healthcare Identifier (IHI) (Australia) — C

- **Package**: `australia-individual-healthcare-identifier-with-c`
- **Source**: [`src/australia_individual_healthcare_identifier.c`](../src/australia_individual_healthcare_identifier.c)
- **Status**: implemented
- **Twin**: the Rust crate `australia-individual-healthcare-identifier`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `australia-individual-healthcare-identifier` components and validator; [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Australia |
| ISO 3166 code | `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes |

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

Where a person finds it: Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Normalization

### `size_t australia_individual_healthcare_identifier_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `8003 6087 6543 2109` | `8003608765432109` |

## Contract

### `australia_individual_healthcare_identifier_result australia_individual_healthcare_identifier_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
- The rules are tried in this order and the first broken is returned:

1. `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH`: too few or too many characters once separators are removed.
3. `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK`, `Err(Error::K)` ↔ `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_K`).

- `australia_individual_healthcare_identifier_validate` returns `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS`.
- `australia_individual_healthcare_identifier_is_valid(x)` is true exactly when `australia_individual_healthcare_identifier_validate(x)` is `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK`.
- `australia_individual_healthcare_identifier_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `australia_individual_healthcare_identifier_parse(x, &v)` returns what `australia_individual_healthcare_identifier_validate(x)` returns; on `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `australia_individual_healthcare_identifier_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH` | `the wrong number of characters` | yes |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_DATE` | `an embedded date that is not a real calendar date` | no |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK` |
| `800360876543210` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH` |
| `0003608765432109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE` |
| `8003600765432109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM` |
| `§003 6087 6543 2109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS` |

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
2. the code in `src/australia_individual_healthcare_identifier.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` component documentation.
