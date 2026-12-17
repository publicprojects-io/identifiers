# Spec: National Code (Iran) — C

- **Package**: `iran-kod-e-melli-with-c`
- **Source**: [`src/iran_kod_e_melli.c`](../src/iran_kod_e_melli.c)
- **Status**: implemented
- **Twin**: the Rust crate `iran-kod-e-melli`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `iran-kod-e-melli` components and validator; [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Iran (ایران (Īrān)) |
| ISO 3166 code | `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes |

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

Where a person finds it: Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Normalization

### `size_t iran_kod_e_melli_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `0499370899` | `0499370899` |

## Contract

### `iran_kod_e_melli_result iran_kod_e_melli_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).
- The rules are tried in this order and the first broken is returned:

1. `IRAN_KOD_E_MELLI_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `IRAN_KOD_E_MELLI_LENGTH`: too few or too many characters once separators are removed.
3. `IRAN_KOD_E_MELLI_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `IRAN_KOD_E_MELLI_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `IRAN_KOD_E_MELLI_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `IRAN_KOD_E_MELLI_OK`, `Err(Error::K)` ↔ `IRAN_KOD_E_MELLI_K`).

- `iran_kod_e_melli_validate` returns `IRAN_KOD_E_MELLI_OK` (zero) or exactly one of the five error kinds; `NULL` gives `IRAN_KOD_E_MELLI_CHARACTERS`.
- `iran_kod_e_melli_is_valid(x)` is true exactly when `iran_kod_e_melli_validate(x)` is `IRAN_KOD_E_MELLI_OK`.
- `iran_kod_e_melli_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `iran_kod_e_melli_parse(x, &v)` returns what `iran_kod_e_melli_validate(x)` returns; on `IRAN_KOD_E_MELLI_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `iran_kod_e_melli_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `IRAN_KOD_E_MELLI_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `IRAN_KOD_E_MELLI_LENGTH` | `the wrong number of characters` | yes |
| `IRAN_KOD_E_MELLI_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `IRAN_KOD_E_MELLI_DATE` | `an embedded date that is not a real calendar date` | no |
| `IRAN_KOD_E_MELLI_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `0499370899` | `IRAN_KOD_E_MELLI_OK` |
| `0499370898` | `IRAN_KOD_E_MELLI_CHECKSUM` |
| `1111111111` | `IRAN_KOD_E_MELLI_STRUCTURE` |
| `049937089` | `IRAN_KOD_E_MELLI_LENGTH` |
| `049937089x` | `IRAN_KOD_E_MELLI_CHARACTERS` |
| `0499370090` | `IRAN_KOD_E_MELLI_OK` |
| `0499370041` | `IRAN_KOD_E_MELLI_OK` |
| `0499370890` | `IRAN_KOD_E_MELLI_CHECKSUM` |
| `§499370899` | `IRAN_KOD_E_MELLI_CHARACTERS` |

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
2. the code in `src/iran_kod_e_melli.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` component documentation.
