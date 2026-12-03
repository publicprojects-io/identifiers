# Spec: Citizen Identification Number (CCCD) (Viet Nam) — C

- **Package**: `viet-nam-can-cuoc-cong-dan-with-c`
- **Source**: [`src/viet_nam_can_cuoc_cong_dan.c`](../src/viet_nam_can_cuoc_cong_dan.c)
- **Status**: implemented
- **Twin**: the Rust crate `viet-nam-can-cuoc-cong-dan`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `viet-nam-can-cuoc-cong-dan` components and validator; [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Viet Nam (Việt Nam) |
| ISO 3166 code | `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Check digit | none published |

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

Where a person finds it: Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

## Format

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

## Normalization

### `size_t viet_nam_can_cuoc_cong_dan_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `001 0 80 123456` | `001080123456` |

## Contract

### `viet_nam_can_cuoc_cong_dan_result viet_nam_can_cuoc_cong_dan_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `VIET_NAM_CAN_CUOC_CONG_DAN_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `VIET_NAM_CAN_CUOC_CONG_DAN_OK`, `Err(Error::K)` ↔ `VIET_NAM_CAN_CUOC_CONG_DAN_K`).

- `viet_nam_can_cuoc_cong_dan_validate` returns `VIET_NAM_CAN_CUOC_CONG_DAN_OK` (zero) or exactly one of the five error kinds; `NULL` gives `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS`.
- `viet_nam_can_cuoc_cong_dan_is_valid(x)` is true exactly when `viet_nam_can_cuoc_cong_dan_validate(x)` is `VIET_NAM_CAN_CUOC_CONG_DAN_OK`.
- `viet_nam_can_cuoc_cong_dan_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `viet_nam_can_cuoc_cong_dan_parse(x, &v)` returns what `viet_nam_can_cuoc_cong_dan_validate(x)` returns; on `VIET_NAM_CAN_CUOC_CONG_DAN_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `viet_nam_can_cuoc_cong_dan_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH` | `the wrong number of characters` | yes |
| `VIET_NAM_CAN_CUOC_CONG_DAN_CHECKSUM` | `the check digit or check letter does not match` | no |
| `VIET_NAM_CAN_CUOC_CONG_DAN_DATE` | `an embedded date that is not a real calendar date` | no |
| `VIET_NAM_CAN_CUOC_CONG_DAN_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001 0 80 123456` | `VIET_NAM_CAN_CUOC_CONG_DAN_OK` |
| `00108012345` | `VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH` |
| `§01 0 80 123456` | `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS` |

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
2. the code in `src/viet_nam_can_cuoc_cong_dan.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` component documentation.
