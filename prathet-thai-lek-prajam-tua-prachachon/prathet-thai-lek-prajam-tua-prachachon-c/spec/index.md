# Spec: National Identification Number (Thailand) — C

- **Package**: `prathet-thai-lek-prajam-tua-prachachon-with-c`
- **Source**: [`src/prathet_thai_lek_prajam_tua_prachachon.c`](../src/prathet_thai_lek_prajam_tua_prachachon.c)
- **Status**: implemented
- **Twin**: the Rust crate `prathet-thai-lek-prajam-tua-prachachon`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `prathet-thai-lek-prajam-tua-prachachon` components and validator; [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)) |
| ISO 3166 code | `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes |

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

Where a person finds it: Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Normalization

### `size_t prathet_thai_lek_prajam_tua_prachachon_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1-1017-00203-51-4` | `1101700203514` |
| `1-1017-00207-03-0` | `1101700207030` |
| `1-1017-00207-03` | `110170020703` |

## Contract

### `prathet_thai_lek_prajam_tua_prachachon_result prathet_thai_lek_prajam_tua_prachachon_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH`: too few or too many characters once separators are removed.
3. `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK`, `Err(Error::K)` ↔ `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_K`).

- `prathet_thai_lek_prajam_tua_prachachon_validate` returns `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` (zero) or exactly one of the five error kinds; `NULL` gives `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS`.
- `prathet_thai_lek_prajam_tua_prachachon_is_valid(x)` is true exactly when `prathet_thai_lek_prajam_tua_prachachon_validate(x)` is `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK`.
- `prathet_thai_lek_prajam_tua_prachachon_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `prathet_thai_lek_prajam_tua_prachachon_parse(x, &v)` returns what `prathet_thai_lek_prajam_tua_prachachon_validate(x)` returns; on `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `prathet_thai_lek_prajam_tua_prachachon_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH` | `the wrong number of characters` | yes |
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_DATE` | `an embedded date that is not a real calendar date` | no |
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1-1017-00203-51-4` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` |
| `1-1017-00207-03-0` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` |
| `1-1017-00207-03` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH` |
| `0101700203514` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM` |
| `§-1017-00203-51-4` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS` |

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
2. the code in `src/prathet_thai_lek_prajam_tua_prachachon.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` component documentation.
