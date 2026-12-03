# Spec: Individual Identification Number (IIN) (Kazakhstan) — C

- **Package**: `qazaqstan-zheke-saikestendiru-nomiri-with-c`
- **Source**: [`src/qazaqstan_zheke_saikestendiru_nomiri.c`](../src/qazaqstan_zheke_saikestendiru_nomiri.c)
- **Status**: implemented
- **Twin**: the Rust crate `qazaqstan-zheke-saikestendiru-nomiri`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `qazaqstan-zheke-saikestendiru-nomiri` components and validator; [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)) |
| ISO 3166 code | `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes |

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

Where a person finds it: Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Normalization

### `size_t qazaqstan_zheke_saikestendiru_nomiri_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `950101300016` | `950101300016` |

## Contract

### `qazaqstan_zheke_saikestendiru_nomiri_result qazaqstan_zheke_saikestendiru_nomiri_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
- The rules are tried in this order and the first broken is returned:

1. `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH`: too few or too many characters once separators are removed.
3. `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE`: the embedded date of birth is not a real calendar date.
5. `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK`, `Err(Error::K)` ↔ `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_K`).

- `qazaqstan_zheke_saikestendiru_nomiri_validate` returns `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK` (zero) or exactly one of the five error kinds; `NULL` gives `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS`.
- `qazaqstan_zheke_saikestendiru_nomiri_is_valid(x)` is true exactly when `qazaqstan_zheke_saikestendiru_nomiri_validate(x)` is `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK`.
- `qazaqstan_zheke_saikestendiru_nomiri_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `qazaqstan_zheke_saikestendiru_nomiri_parse(x, &v)` returns what `qazaqstan_zheke_saikestendiru_nomiri_validate(x)` returns; on `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `qazaqstan_zheke_saikestendiru_nomiri_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH` | `the wrong number of characters` | yes |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE` | `an embedded date that is not a real calendar date` | yes |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `950101300016` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK` |
| `850101701234` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE` |
| `851301501234` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE` |
| `8501015012` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH` |
| `050101300016` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM` |
| `§50101300016` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS` |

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
2. the code in `src/qazaqstan_zheke_saikestendiru_nomiri.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` component documentation.
