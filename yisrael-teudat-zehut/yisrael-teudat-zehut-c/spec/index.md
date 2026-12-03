# Spec: Israeli Identity Number (Israel) — C

- **Package**: `yisrael-teudat-zehut-with-c`
- **Source**: [`src/yisrael_teudat_zehut.c`](../src/yisrael_teudat_zehut.c)
- **Status**: implemented
- **Twin**: the Rust crate `yisrael-teudat-zehut`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `yisrael-teudat-zehut` components and validator; [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)) |
| ISO 3166 code | `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes |

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

Where a person finds it: Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Normalization

### `size_t yisrael_teudat_zehut_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `000000018` | `000000018` |

## Contract

### `yisrael_teudat_zehut_result yisrael_teudat_zehut_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.
- The rules are tried in this order and the first broken is returned:

1. `YISRAEL_TEUDAT_ZEHUT_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `YISRAEL_TEUDAT_ZEHUT_LENGTH`: too few or too many characters once separators are removed.
3. `YISRAEL_TEUDAT_ZEHUT_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `YISRAEL_TEUDAT_ZEHUT_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `YISRAEL_TEUDAT_ZEHUT_OK`, `Err(Error::K)` ↔ `YISRAEL_TEUDAT_ZEHUT_K`).

- `yisrael_teudat_zehut_validate` returns `YISRAEL_TEUDAT_ZEHUT_OK` (zero) or exactly one of the five error kinds; `NULL` gives `YISRAEL_TEUDAT_ZEHUT_CHARACTERS`.
- `yisrael_teudat_zehut_is_valid(x)` is true exactly when `yisrael_teudat_zehut_validate(x)` is `YISRAEL_TEUDAT_ZEHUT_OK`.
- `yisrael_teudat_zehut_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `yisrael_teudat_zehut_parse(x, &v)` returns what `yisrael_teudat_zehut_validate(x)` returns; on `YISRAEL_TEUDAT_ZEHUT_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `yisrael_teudat_zehut_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `YISRAEL_TEUDAT_ZEHUT_LENGTH` | `the wrong number of characters` | yes |
| `YISRAEL_TEUDAT_ZEHUT_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `YISRAEL_TEUDAT_ZEHUT_DATE` | `an embedded date that is not a real calendar date` | no |
| `YISRAEL_TEUDAT_ZEHUT_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `000000018` | `YISRAEL_TEUDAT_ZEHUT_OK` |
| `123456782` | `YISRAEL_TEUDAT_ZEHUT_OK` |
| `123456783` | `YISRAEL_TEUDAT_ZEHUT_CHECKSUM` |
| `18` | `YISRAEL_TEUDAT_ZEHUT_LENGTH` |
| `12345678x` | `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` |
| `000000019` | `YISRAEL_TEUDAT_ZEHUT_CHECKSUM` |
| `§00000018` | `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` |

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
2. the code in `src/yisrael_teudat_zehut.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` component documentation.
