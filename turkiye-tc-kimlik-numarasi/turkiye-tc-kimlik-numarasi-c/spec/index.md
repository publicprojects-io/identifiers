# Spec: Turkish Republic Identity Number (Turkey) — C

- **Package**: `turkiye-tc-kimlik-numarasi-with-c`
- **Source**: [`src/turkiye_tc_kimlik_numarasi.c`](../src/turkiye_tc_kimlik_numarasi.c)
- **Status**: implemented
- **Twin**: the Rust crate `turkiye-tc-kimlik-numarasi`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `turkiye-tc-kimlik-numarasi` components and validator; [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Turkey (Türkiye) |
| ISO 3166 code | `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes |

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

Where a person finds it: Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Normalization

### `size_t turkiye_tc_kimlik_numarasi_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `10000000146` | `10000000146` |

## Contract

### `turkiye_tc_kimlik_numarasi_result turkiye_tc_kimlik_numarasi_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `TURKIYE_TC_KIMLIK_NUMARASI_LENGTH`: too few or too many characters once separators are removed.
3. `TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `TURKIYE_TC_KIMLIK_NUMARASI_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `TURKIYE_TC_KIMLIK_NUMARASI_OK`, `Err(Error::K)` ↔ `TURKIYE_TC_KIMLIK_NUMARASI_K`).

- `turkiye_tc_kimlik_numarasi_validate` returns `TURKIYE_TC_KIMLIK_NUMARASI_OK` (zero) or exactly one of the five error kinds; `NULL` gives `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS`.
- `turkiye_tc_kimlik_numarasi_is_valid(x)` is true exactly when `turkiye_tc_kimlik_numarasi_validate(x)` is `TURKIYE_TC_KIMLIK_NUMARASI_OK`.
- `turkiye_tc_kimlik_numarasi_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `turkiye_tc_kimlik_numarasi_parse(x, &v)` returns what `turkiye_tc_kimlik_numarasi_validate(x)` returns; on `TURKIYE_TC_KIMLIK_NUMARASI_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `turkiye_tc_kimlik_numarasi_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `TURKIYE_TC_KIMLIK_NUMARASI_LENGTH` | `the wrong number of characters` | yes |
| `TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `TURKIYE_TC_KIMLIK_NUMARASI_DATE` | `an embedded date that is not a real calendar date` | no |
| `TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `10000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_OK` |
| `1234567890` | `TURKIYE_TC_KIMLIK_NUMARASI_LENGTH` |
| `1234567890x` | `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` |
| `00000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE` |
| `20000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM` |
| `§0000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` |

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
2. the code in `src/turkiye_tc_kimlik_numarasi.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` component documentation.
