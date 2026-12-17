# Spec: Ayushman Bharat Health Account (ABHA) Number (India) — C

- **Package**: `bharat-ayushman-bharat-health-account-number-with-c`
- **Source**: [`src/bharat_ayushman_bharat_health_account_number.c`](../src/bharat_ayushman_bharat_health_account_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-ayushman-bharat-health-account-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-ayushman-bharat-health-account-number` components and validator; [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published |

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

Where a person finds it: Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Normalization

### `size_t bharat_ayushman_bharat_health_account_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12-3456-7890-1234` | `12345678901234` |

## Contract

### `bharat_ayushman_bharat_health_account_number_result bharat_ayushman_bharat_health_account_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).
- The rules are tried in this order and the first broken is returned:

1. `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK`, `Err(Error::K)` ↔ `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_K`).

- `bharat_ayushman_bharat_health_account_number_validate` returns `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS`.
- `bharat_ayushman_bharat_health_account_number_is_valid(x)` is true exactly when `bharat_ayushman_bharat_health_account_number_validate(x)` is `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK`.
- `bharat_ayushman_bharat_health_account_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `bharat_ayushman_bharat_health_account_number_parse(x, &v)` returns what `bharat_ayushman_bharat_health_account_number_validate(x)` returns; on `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `bharat_ayushman_bharat_health_account_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK` |
| `1234567890123` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH` |
| `§2-3456-7890-1234` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS` |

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
2. the code in `src/bharat_ayushman_bharat_health_account_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` component documentation.
