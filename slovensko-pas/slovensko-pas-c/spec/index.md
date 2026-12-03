# Spec: National Passport Number (Slovakia) — C

- **Package**: `slovensko-pas-with-c`
- **Source**: [`src/slovensko_pas.c`](../src/slovensko_pas.c)
- **Status**: implemented
- **Twin**: the Rust crate `slovensko-pas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `slovensko-pas` components and validator; [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Slovakia (Slovensko) |
| ISO 3166 code | `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published |

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

Where a person finds it: Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Normalization

### `size_t slovensko_pas_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `AB1234567` | `AB1234567` |

## Contract

### `slovensko_pas_result slovensko_pas_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two upper-case letters followed by seven digits. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `SLOVENSKO_PAS_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SLOVENSKO_PAS_LENGTH`: too few or too many characters once separators are removed.
3. `SLOVENSKO_PAS_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SLOVENSKO_PAS_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SLOVENSKO_PAS_OK`, `Err(Error::K)` ↔ `SLOVENSKO_PAS_K`).

- `slovensko_pas_validate` returns `SLOVENSKO_PAS_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SLOVENSKO_PAS_CHARACTERS`.
- `slovensko_pas_is_valid(x)` is true exactly when `slovensko_pas_validate(x)` is `SLOVENSKO_PAS_OK`.
- `slovensko_pas_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `slovensko_pas_parse(x, &v)` returns what `slovensko_pas_validate(x)` returns; on `SLOVENSKO_PAS_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `slovensko_pas_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SLOVENSKO_PAS_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SLOVENSKO_PAS_LENGTH` | `the wrong number of characters` | yes |
| `SLOVENSKO_PAS_CHECKSUM` | `the check digit or check letter does not match` | no |
| `SLOVENSKO_PAS_DATE` | `an embedded date that is not a real calendar date` | no |
| `SLOVENSKO_PAS_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `AB1234567` | `SLOVENSKO_PAS_OK` |
| `AB123456` | `SLOVENSKO_PAS_LENGTH` |
| `0B1234567` | `SLOVENSKO_PAS_STRUCTURE` |
| `§B1234567` | `SLOVENSKO_PAS_CHARACTERS` |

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
2. the code in `src/slovensko_pas.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` component documentation.
