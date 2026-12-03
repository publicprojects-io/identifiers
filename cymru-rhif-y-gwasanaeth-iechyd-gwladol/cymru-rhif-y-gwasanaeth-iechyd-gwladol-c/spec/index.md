# Spec: National Health Service (NHS) Number (Wales) — C

- **Package**: `cymru-rhif-y-gwasanaeth-iechyd-gwladol-with-c`
- **Source**: [`src/cymru_rhif_y_gwasanaeth_iechyd_gwladol.c`](../src/cymru_rhif_y_gwasanaeth_iechyd_gwladol.c)
- **Status**: implemented
- **Twin**: the Rust crate `cymru-rhif-y-gwasanaeth-iechyd-gwladol`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Wales (Cymru) |
| ISO 3166 code | `GB-CYM` |
| Identifier | National Health Service (NHS) Number |
| Native name | Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) |
| Check digit | yes |

Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the Isle of Man and issued at birth or on first registration with a GP.

Where a person finds it: NHS Wales medical card, GP correspondence, prescriptions, hospital appointment letters, and the NHS Wales App.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit (shared with England and the Isle of Man).

## Normalization

### `size_t cymru_rhif_y_gwasanaeth_iechyd_gwladol_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `943 476 5919` | `9434765919` |
| `943 476 5900` | `9434765900` |
| `999 999 9999` | `9999999999` |
| `943 476 5918` | `9434765918` |
| `943 476 5960` | `9434765960` |
| `943 476 591` | `943476591` |
| `943 476 59190` | `94347659190` |
| `943 476 591X` | `943476591X` |

## Contract

### `cymru_rhif_y_gwasanaeth_iechyd_gwladol_result cymru_rhif_y_gwasanaeth_iechyd_gwladol_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_LENGTH`: too few or too many characters once separators are removed.
3. `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK`, `Err(Error::K)` ↔ `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_K`).

- `cymru_rhif_y_gwasanaeth_iechyd_gwladol_validate` returns `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHARACTERS`.
- `cymru_rhif_y_gwasanaeth_iechyd_gwladol_is_valid(x)` is true exactly when `cymru_rhif_y_gwasanaeth_iechyd_gwladol_validate(x)` is `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK`.
- `cymru_rhif_y_gwasanaeth_iechyd_gwladol_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `cymru_rhif_y_gwasanaeth_iechyd_gwladol_parse(x, &v)` returns what `cymru_rhif_y_gwasanaeth_iechyd_gwladol_validate(x)` returns; on `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `cymru_rhif_y_gwasanaeth_iechyd_gwladol_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_LENGTH` | `the wrong number of characters` | yes |
| `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_DATE` | `an embedded date that is not a real calendar date` | no |
| `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` |
| `9434765919` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` |
| `943 476 5900` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` |
| `999 999 9999` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` |
| `943 476 5918` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHECKSUM` |
| `943 476 5960` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHECKSUM` |
| `943 476 591` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_LENGTH` |
| `943 476 59190` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_LENGTH` |
| `943 476 591X` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHARACTERS` |
| (empty string) | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHARACTERS` |
| `9434765080` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_OK` |
| `9434765030` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHECKSUM` |
| `9434765918` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHECKSUM` |
| `§43 476 5919` | `CYMRU_RHIF_Y_GWASANAETH_IECHYD_GWLADOL_CHARACTERS` |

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
2. the code in `src/cymru_rhif_y_gwasanaeth_iechyd_gwladol.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol-input` and `cymru-rhif-y-gwasanaeth-iechyd-gwladol-view` component documentation.
