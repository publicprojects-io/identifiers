# Spec: Personal Code (Lithuania) — C

- **Package**: `lietuva-asmens-kodas-with-c`
- **Source**: [`src/lietuva_asmens_kodas.c`](../src/lietuva_asmens_kodas.c)
- **Status**: implemented
- **Twin**: the Rust crate `lietuva-asmens-kodas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `lietuva-asmens-kodas` components and validator; [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Lithuania (Lietuva) |
| ISO 3166 code | `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes |

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

Where a person finds it: Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Normalization

### `size_t lietuva_asmens_kodas_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `33309240064` | `33309240064` |

## Contract

### `lietuva_asmens_kodas_result lietuva_asmens_kodas_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
- The rules are tried in this order and the first broken is returned:

1. `LIETUVA_ASMENS_KODAS_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LIETUVA_ASMENS_KODAS_LENGTH`: too few or too many characters once separators are removed.
3. `LIETUVA_ASMENS_KODAS_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `LIETUVA_ASMENS_KODAS_DATE`: the embedded date of birth is not a real calendar date.
5. `LIETUVA_ASMENS_KODAS_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `LIETUVA_ASMENS_KODAS_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `LIETUVA_ASMENS_KODAS_OK`, `Err(Error::K)` ↔ `LIETUVA_ASMENS_KODAS_K`).

- `lietuva_asmens_kodas_validate` returns `LIETUVA_ASMENS_KODAS_OK` (zero) or exactly one of the five error kinds; `NULL` gives `LIETUVA_ASMENS_KODAS_CHARACTERS`.
- `lietuva_asmens_kodas_is_valid(x)` is true exactly when `lietuva_asmens_kodas_validate(x)` is `LIETUVA_ASMENS_KODAS_OK`.
- `lietuva_asmens_kodas_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `lietuva_asmens_kodas_parse(x, &v)` returns what `lietuva_asmens_kodas_validate(x)` returns; on `LIETUVA_ASMENS_KODAS_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `lietuva_asmens_kodas_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LIETUVA_ASMENS_KODAS_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `LIETUVA_ASMENS_KODAS_LENGTH` | `the wrong number of characters` | yes |
| `LIETUVA_ASMENS_KODAS_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `LIETUVA_ASMENS_KODAS_DATE` | `an embedded date that is not a real calendar date` | yes |
| `LIETUVA_ASMENS_KODAS_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `33309240064` | `LIETUVA_ASMENS_KODAS_OK` |
| `39001010841` | `LIETUVA_ASMENS_KODAS_OK` |
| `39001010590` | `LIETUVA_ASMENS_KODAS_OK` |
| `3900101000` | `LIETUVA_ASMENS_KODAS_LENGTH` |
| `3900101000x` | `LIETUVA_ASMENS_KODAS_CHARACTERS` |
| `03309240064` | `LIETUVA_ASMENS_KODAS_STRUCTURE` |
| `33319240064` | `LIETUVA_ASMENS_KODAS_DATE` |
| `13309240064` | `LIETUVA_ASMENS_KODAS_CHECKSUM` |
| `§3309240064` | `LIETUVA_ASMENS_KODAS_CHARACTERS` |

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
2. the code in `src/lietuva_asmens_kodas.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` component documentation.
