# Spec: Resident Registration Number (RRN) (South Korea) — C

- **Package**: `hanguk-jumin-deungnok-beonho-with-c`
- **Source**: [`src/hanguk_jumin_deungnok_beonho.c`](../src/hanguk_jumin_deungnok_beonho.c)
- **Status**: implemented
- **Twin**: the Rust crate `hanguk-jumin-deungnok-beonho`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `hanguk-jumin-deungnok-beonho` components and validator; [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)) |
| ISO 3166 code | `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Check digit | none published |

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

Where a person finds it: Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Normalization

### `size_t hanguk_jumin_deungnok_beonho_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `800101-1234567` | `8001011234567` |
| `000229-3000000` | `0002293000000` |
| `000229-1000000` | `0002291000000` |

## Contract

### `hanguk_jumin_deungnok_beonho_result hanguk_jumin_deungnok_beonho_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.
- The rules are tried in this order and the first broken is returned:

1. `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH`: too few or too many characters once separators are removed.
3. `HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK`, `Err(Error::K)` ↔ `HANGUK_JUMIN_DEUNGNOK_BEONHO_K`).

- `hanguk_jumin_deungnok_beonho_validate` returns `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` (zero) or exactly one of the five error kinds; `NULL` gives `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS`.
- `hanguk_jumin_deungnok_beonho_is_valid(x)` is true exactly when `hanguk_jumin_deungnok_beonho_validate(x)` is `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK`.
- `hanguk_jumin_deungnok_beonho_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `hanguk_jumin_deungnok_beonho_parse(x, &v)` returns what `hanguk_jumin_deungnok_beonho_validate(x)` returns; on `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `hanguk_jumin_deungnok_beonho_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH` | `the wrong number of characters` | yes |
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHECKSUM` | `the check digit or check letter does not match` | no |
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE` | `an embedded date that is not a real calendar date` | yes |
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `800101-1234567` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` |
| `000229-3000000` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` |
| `000229-1000000` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE` |
| `800101123456` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH` |
| `§00101-1234567` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS` |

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
2. the code in `src/hanguk_jumin_deungnok_beonho.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` component documentation.
