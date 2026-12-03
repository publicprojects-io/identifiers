# Spec: Population Identification Number (NIK) (Indonesia) — C

- **Package**: `indonesia-nomor-induk-kependudukan-with-c`
- **Source**: [`src/indonesia_nomor_induk_kependudukan.c`](../src/indonesia_nomor_induk_kependudukan.c)
- **Status**: implemented
- **Twin**: the Rust crate `indonesia-nomor-induk-kependudukan`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `indonesia-nomor-induk-kependudukan` components and validator; [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Indonesia |
| ISO 3166 code | `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published |

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

Where a person finds it: Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Normalization

### `size_t indonesia_nomor_induk_kependudukan_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `3171 0145 0180 0001` | `3171014501800001` |

## Contract

### `indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.
- The rules are tried in this order and the first broken is returned:

1. `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH`: too few or too many characters once separators are removed.
3. `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK`, `Err(Error::K)` ↔ `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_K`).

- `indonesia_nomor_induk_kependudukan_validate` returns `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` (zero) or exactly one of the five error kinds; `NULL` gives `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS`.
- `indonesia_nomor_induk_kependudukan_is_valid(x)` is true exactly when `indonesia_nomor_induk_kependudukan_validate(x)` is `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK`.
- `indonesia_nomor_induk_kependudukan_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `indonesia_nomor_induk_kependudukan_parse(x, &v)` returns what `indonesia_nomor_induk_kependudukan_validate(x)` returns; on `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `indonesia_nomor_induk_kependudukan_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH` | `the wrong number of characters` | yes |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHECKSUM` | `the check digit or check letter does not match` | no |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE` | `an embedded date that is not a real calendar date` | yes |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `3171 0145 0180 0001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171010110800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171015110800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171013110800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171011113800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE` |
| `317101011080000` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH` |
| `0071014501800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE` |
| `§171 0145 0180 0001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS` |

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
2. the code in `src/indonesia_nomor_induk_kependudukan.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` component documentation.
