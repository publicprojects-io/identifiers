# Spec: Lithuanian Passport Number (Lithuania) — C

- **Package**: `lietuva-pasas-with-c`
- **Source**: [`src/lietuva_pasas.c`](../src/lietuva_pasas.c)
- **Status**: implemented
- **Twin**: the Rust crate `lietuva-pasas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `lietuva-pasas` components and validator; [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Lithuania (Lietuva) |
| ISO 3166 code | `LT` |
| Identifier | Lithuanian Passport Number |
| Native name | Pasas |
| Check digit | none published |

Eight-digit passport-document number printed on the Lithuanian passport (the same document number form is also used on the national ID card).

Where a person finds it: Lithuanian passport (Pasas) and national ID card issued by the Migration Department.

## Format

8-digit passport or identity card number.

## Normalization

### `size_t lietuva_pasas_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `lietuva_pasas_result lietuva_pasas_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, for a passport or an identity card. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `LIETUVA_PASAS_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LIETUVA_PASAS_LENGTH`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `LIETUVA_PASAS_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `LIETUVA_PASAS_OK`, `Err(Error::K)` ↔ `LIETUVA_PASAS_K`).

- `lietuva_pasas_validate` returns `LIETUVA_PASAS_OK` (zero) or exactly one of the five error kinds; `NULL` gives `LIETUVA_PASAS_CHARACTERS`.
- `lietuva_pasas_is_valid(x)` is true exactly when `lietuva_pasas_validate(x)` is `LIETUVA_PASAS_OK`.
- `lietuva_pasas_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `lietuva_pasas_parse(x, &v)` returns what `lietuva_pasas_validate(x)` returns; on `LIETUVA_PASAS_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `lietuva_pasas_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LIETUVA_PASAS_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `LIETUVA_PASAS_LENGTH` | `the wrong number of characters` | yes |
| `LIETUVA_PASAS_CHECKSUM` | `the check digit or check letter does not match` | no |
| `LIETUVA_PASAS_DATE` | `an embedded date that is not a real calendar date` | no |
| `LIETUVA_PASAS_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678` | `LIETUVA_PASAS_OK` |
| `1234567` | `LIETUVA_PASAS_LENGTH` |
| `§2345678` | `LIETUVA_PASAS_CHARACTERS` |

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
2. the code in `src/lietuva_pasas.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)
- Lily Design System `lietuva-pasas-input` and `lietuva-pasas-view` component documentation.
