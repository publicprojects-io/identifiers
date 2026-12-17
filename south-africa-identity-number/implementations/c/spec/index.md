# Spec: South African Identity Number (South Africa) — C

- **Package**: `south-africa-identity-number-with-c`
- **Source**: [`src/south_africa_identity_number.c`](../src/south_africa_identity_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `south-africa-identity-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `south-africa-identity-number` components and validator; [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | South Africa |
| ISO 3166 code | `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes |

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

Where a person finds it: Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Normalization

### `size_t south_africa_identity_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `8001015009087` | `8001015009087` |

## Contract

### `south_africa_identity_number_result south_africa_identity_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.
- The rules are tried in this order and the first broken is returned:

1. `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `SOUTH_AFRICA_IDENTITY_NUMBER_DATE`: the embedded date of birth is not a real calendar date.
4. `SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
5. `SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SOUTH_AFRICA_IDENTITY_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SOUTH_AFRICA_IDENTITY_NUMBER_OK`, `Err(Error::K)` ↔ `SOUTH_AFRICA_IDENTITY_NUMBER_K`).

- `south_africa_identity_number_validate` returns `SOUTH_AFRICA_IDENTITY_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS`.
- `south_africa_identity_number_is_valid(x)` is true exactly when `south_africa_identity_number_validate(x)` is `SOUTH_AFRICA_IDENTITY_NUMBER_OK`.
- `south_africa_identity_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `south_africa_identity_number_parse(x, &v)` returns what `south_africa_identity_number_validate(x)` returns; on `SOUTH_AFRICA_IDENTITY_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `south_africa_identity_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `SOUTH_AFRICA_IDENTITY_NUMBER_DATE` | `an embedded date that is not a real calendar date` | yes |
| `SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `8001015009087` | `SOUTH_AFRICA_IDENTITY_NUMBER_OK` |
| `8001015009086` | `SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM` |
| `8013015009087` | `SOUTH_AFRICA_IDENTITY_NUMBER_DATE` |
| `800101500908` | `SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH` |
| `800101500908x` | `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` |
| `8001015009287` | `SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE` |
| `§001015009087` | `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` |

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
2. the code in `src/south_africa_identity_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` component documentation.
