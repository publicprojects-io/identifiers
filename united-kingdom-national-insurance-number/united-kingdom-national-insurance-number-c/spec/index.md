# Spec: National Insurance Number (NINO) (United Kingdom) — C

- **Package**: `united-kingdom-national-insurance-number-with-c`
- **Source**: [`src/united_kingdom_national_insurance_number.c`](../src/united_kingdom_national_insurance_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-insurance-number` components and validator; [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United Kingdom |
| ISO 3166 code | `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published |

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

Where a person finds it: Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Normalization

### `size_t united_kingdom_national_insurance_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `AB 12 34 56 C` | `AB123456C` |

## Contract

### `united_kingdom_national_insurance_number_result united_kingdom_national_insurance_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
- The rules are tried in this order and the first broken is returned:

1. `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK`, `Err(Error::K)` ↔ `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_K`).

- `united_kingdom_national_insurance_number_validate` returns `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS`.
- `united_kingdom_national_insurance_number_is_valid(x)` is true exactly when `united_kingdom_national_insurance_number_validate(x)` is `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK`.
- `united_kingdom_national_insurance_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `united_kingdom_national_insurance_number_parse(x, &v)` returns what `united_kingdom_national_insurance_number_validate(x)` returns; on `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `united_kingdom_national_insurance_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` |
| `JG103759A` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` |
| `DA123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `AO123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `BG123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `ZZ123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `AB123456E` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `AB12345C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH` |
| `AB123456A` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` |
| `§B 12 34 56 C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS` |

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
2. the code in `src/united_kingdom_national_insurance_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` component documentation.
