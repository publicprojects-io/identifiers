# Spec: PhilSys Card Number (PCN) (Philippines) — C

- **Package**: `pilipinas-philsys-card-number-with-c`
- **Source**: [`src/pilipinas_philsys_card_number.c`](../src/pilipinas_philsys_card_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `pilipinas-philsys-card-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `pilipinas-philsys-card-number` components and validator; [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Philippines (Pilipinas) |
| ISO 3166 code | `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published |

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

Where a person finds it: Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

## Format

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Normalization

### `size_t pilipinas_philsys_card_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1234-5678-9012-3456` | `1234567890123456` |

## Contract

### `pilipinas_philsys_card_number_result pilipinas_philsys_card_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.
- The rules are tried in this order and the first broken is returned:

1. `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `PILIPINAS_PHILSYS_CARD_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `PILIPINAS_PHILSYS_CARD_NUMBER_OK`, `Err(Error::K)` ↔ `PILIPINAS_PHILSYS_CARD_NUMBER_K`).

- `pilipinas_philsys_card_number_validate` returns `PILIPINAS_PHILSYS_CARD_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS`.
- `pilipinas_philsys_card_number_is_valid(x)` is true exactly when `pilipinas_philsys_card_number_validate(x)` is `PILIPINAS_PHILSYS_CARD_NUMBER_OK`.
- `pilipinas_philsys_card_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `pilipinas_philsys_card_number_parse(x, &v)` returns what `pilipinas_philsys_card_number_validate(x)` returns; on `PILIPINAS_PHILSYS_CARD_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `pilipinas_philsys_card_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `PILIPINAS_PHILSYS_CARD_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `PILIPINAS_PHILSYS_CARD_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `PILIPINAS_PHILSYS_CARD_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234-5678-9012-3456` | `PILIPINAS_PHILSYS_CARD_NUMBER_OK` |
| `123456789012` | `PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH` |
| `§234-5678-9012-3456` | `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS` |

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
2. the code in `src/pilipinas_philsys_card_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` component documentation.
