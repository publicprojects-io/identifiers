# Spec: Computerized National Identity Card Number (CNIC) (Pakistan) — C

- **Package**: `pakistan-computerized-national-identity-card-with-c`
- **Source**: [`src/pakistan_computerized_national_identity_card.c`](../src/pakistan_computerized_national_identity_card.c)
- **Status**: implemented
- **Twin**: the Rust crate `pakistan-computerized-national-identity-card`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `pakistan-computerized-national-identity-card` components and validator; [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)) |
| ISO 3166 code | `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published |

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

Where a person finds it: Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Normalization

### `size_t pakistan_computerized_national_identity_card_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `35202-1234567-1` | `3520212345671` |

## Contract

### `pakistan_computerized_national_identity_card_result pakistan_computerized_national_identity_card_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH`: too few or too many characters once separators are removed.
3. `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK`, `Err(Error::K)` ↔ `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_K`).

- `pakistan_computerized_national_identity_card_validate` returns `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK` (zero) or exactly one of the five error kinds; `NULL` gives `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS`.
- `pakistan_computerized_national_identity_card_is_valid(x)` is true exactly when `pakistan_computerized_national_identity_card_validate(x)` is `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK`.
- `pakistan_computerized_national_identity_card_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `pakistan_computerized_national_identity_card_parse(x, &v)` returns what `pakistan_computerized_national_identity_card_validate(x)` returns; on `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `pakistan_computerized_national_identity_card_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH` | `the wrong number of characters` | yes |
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHECKSUM` | `the check digit or check letter does not match` | no |
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_DATE` | `an embedded date that is not a real calendar date` | no |
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `35202-1234567-1` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK` |
| `352021234567` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH` |
| `0520212345671` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE` |
| `§5202-1234567-1` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS` |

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
2. the code in `src/pakistan_computerized_national_identity_card.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` component documentation.
