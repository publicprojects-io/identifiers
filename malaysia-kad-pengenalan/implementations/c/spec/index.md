# Spec: MyKad Number (NRIC) (Malaysia) — C

- **Package**: `malaysia-kad-pengenalan-with-c`
- **Source**: [`src/malaysia_kad_pengenalan.c`](../src/malaysia_kad_pengenalan.c)
- **Status**: implemented
- **Twin**: the Rust crate `malaysia-kad-pengenalan`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `malaysia-kad-pengenalan` components and validator; [MyKad](https://en.wikipedia.org/wiki/MyKad)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Malaysia |
| ISO 3166 code | `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published |

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

Where a person finds it: Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Normalization

### `size_t malaysia_kad_pengenalan_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `800101-14-5678` | `800101145678` |
| `801301-14-5678` | `801301145678` |
| `800431-14-5678` | `800431145678` |
| `800101-14-567` | `80010114567` |
| `800101-14-567x` | `80010114567x` |
| `990229-14-5678` | `990229145678` |
| `800230-14-5678` | `800230145678` |

## Contract

### `malaysia_kad_pengenalan_result malaysia_kad_pengenalan_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.
- The rules are tried in this order and the first broken is returned:

1. `MALAYSIA_KAD_PENGENALAN_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `MALAYSIA_KAD_PENGENALAN_LENGTH`: too few or too many characters once separators are removed.
3. `MALAYSIA_KAD_PENGENALAN_DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `MALAYSIA_KAD_PENGENALAN_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `MALAYSIA_KAD_PENGENALAN_OK`, `Err(Error::K)` ↔ `MALAYSIA_KAD_PENGENALAN_K`).

- `malaysia_kad_pengenalan_validate` returns `MALAYSIA_KAD_PENGENALAN_OK` (zero) or exactly one of the five error kinds; `NULL` gives `MALAYSIA_KAD_PENGENALAN_CHARACTERS`.
- `malaysia_kad_pengenalan_is_valid(x)` is true exactly when `malaysia_kad_pengenalan_validate(x)` is `MALAYSIA_KAD_PENGENALAN_OK`.
- `malaysia_kad_pengenalan_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `malaysia_kad_pengenalan_parse(x, &v)` returns what `malaysia_kad_pengenalan_validate(x)` returns; on `MALAYSIA_KAD_PENGENALAN_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `malaysia_kad_pengenalan_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `MALAYSIA_KAD_PENGENALAN_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `MALAYSIA_KAD_PENGENALAN_LENGTH` | `the wrong number of characters` | yes |
| `MALAYSIA_KAD_PENGENALAN_CHECKSUM` | `the check digit or check letter does not match` | no |
| `MALAYSIA_KAD_PENGENALAN_DATE` | `an embedded date that is not a real calendar date` | yes |
| `MALAYSIA_KAD_PENGENALAN_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `800101-14-5678` | `MALAYSIA_KAD_PENGENALAN_OK` |
| `801301-14-5678` | `MALAYSIA_KAD_PENGENALAN_DATE` |
| `800431-14-5678` | `MALAYSIA_KAD_PENGENALAN_DATE` |
| `800101-14-567` | `MALAYSIA_KAD_PENGENALAN_LENGTH` |
| `800101-14-567x` | `MALAYSIA_KAD_PENGENALAN_CHARACTERS` |
| `990229-14-5678` | `MALAYSIA_KAD_PENGENALAN_OK` |
| `800230-14-5678` | `MALAYSIA_KAD_PENGENALAN_DATE` |
| `§00101-14-5678` | `MALAYSIA_KAD_PENGENALAN_CHARACTERS` |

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
2. the code in `src/malaysia_kad_pengenalan.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` component documentation.
