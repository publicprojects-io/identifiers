# Spec: Tax Identification Number (NIP) (Poland) — C

- **Package**: `polska-numer-identyfikacji-podatkowej-with-c`
- **Source**: [`src/polska_numer_identyfikacji_podatkowej.c`](../src/polska_numer_identyfikacji_podatkowej.c)
- **Status**: implemented
- **Twin**: the Rust crate `polska-numer-identyfikacji-podatkowej`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `polska-numer-identyfikacji-podatkowej` components and validator; [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Poland (Polska) |
| ISO 3166 code | `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes |

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

Where a person finds it: NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

## Format

10 numeric digits used for tax identification.

## Normalization

### `size_t polska_numer_identyfikacji_podatkowej_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `123-456-32-18` | `1234563218` |
| `526-025-02-74` | `5260250274` |
| `526-025-02` | `52602502` |

## Contract

### `polska_numer_identyfikacji_podatkowej_result polska_numer_identyfikacji_podatkowej_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH`: too few or too many characters once separators are removed.
3. `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK`, `Err(Error::K)` ↔ `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_K`).

- `polska_numer_identyfikacji_podatkowej_validate` returns `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` (zero) or exactly one of the five error kinds; `NULL` gives `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS`.
- `polska_numer_identyfikacji_podatkowej_is_valid(x)` is true exactly when `polska_numer_identyfikacji_podatkowej_validate(x)` is `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK`.
- `polska_numer_identyfikacji_podatkowej_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `polska_numer_identyfikacji_podatkowej_parse(x, &v)` returns what `polska_numer_identyfikacji_podatkowej_validate(x)` returns; on `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `polska_numer_identyfikacji_podatkowej_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH` | `the wrong number of characters` | yes |
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_DATE` | `an embedded date that is not a real calendar date` | no |
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123-456-32-18` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` |
| `526-025-02-74` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` |
| `526-025-02` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH` |
| `0234563218` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM` |
| `§23-456-32-18` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS` |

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
2. the code in `src/polska_numer_identyfikacji_podatkowej.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` component documentation.
