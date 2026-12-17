# Spec: National Register Number (NRN) (Belgium) — C

- **Package**: `belgique-numero-de-registre-national-with-c`
- **Source**: [`src/belgique_numero_de_registre_national.c`](../src/belgique_numero_de_registre_national.c)
- **Status**: implemented
- **Twin**: the Rust crate `belgique-numero-de-registre-national`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `belgique-numero-de-registre-national` components and validator; [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien) |
| ISO 3166 code | `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes |

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

Where a person finds it: Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Normalization

### `size_t belgique_numero_de_registre_national_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `85.07.30-033.28` | `85073003328` |
| `85.07.30-033.29` | `85073003329` |
| `85.19.30-033.28` | `85193003328` |
| `85.07.32-033.28` | `85073203328` |
| `85.07.30-000.28` | `85073000028` |
| `85.07.30-033.2` | `8507300332` |
| `85.07.30-033.2x` | `8507300332x` |
| `20.01.01-001.37` | `20010100137` |
| `00.01.01-001.05` | `00010100105` |
| `85.27.30-033.71` | `85273003371` |
| `85.47.30-033.17` | `85473003317` |
| `85.00.00-001.38` | `85000000138` |
| `85.13.01-001.00` | `85130100100` |
| `85.07.30-000.61` | `85073000061` |

## Contract

### `belgique_numero_de_registre_national_result belgique_numero_de_registre_national_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.
- The rules are tried in this order and the first broken is returned:

1. `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH`: too few or too many characters once separators are removed.
3. `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE`: the embedded date of birth is not a real calendar date.
4. `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
5. `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK`, `Err(Error::K)` ↔ `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_K`).

- `belgique_numero_de_registre_national_validate` returns `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS`.
- `belgique_numero_de_registre_national_is_valid(x)` is true exactly when `belgique_numero_de_registre_national_validate(x)` is `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK`.
- `belgique_numero_de_registre_national_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `belgique_numero_de_registre_national_parse(x, &v)` returns what `belgique_numero_de_registre_national_validate(x)` returns; on `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `belgique_numero_de_registre_national_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH` | `the wrong number of characters` | yes |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` | `an embedded date that is not a real calendar date` | yes |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.07.30-033.29` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM` |
| `85.19.30-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` |
| `85.07.32-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` |
| `85.07.30-000.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE` |
| `85.07.30-033.2` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH` |
| `85.07.30-033.2x` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` |
| `20.01.01-001.37` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `00.01.01-001.05` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.27.30-033.71` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.47.30-033.17` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.00.00-001.38` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.13.01-001.00` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` |
| `85.07.30-000.61` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE` |
| `§5.07.30-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` |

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
2. the code in `src/belgique_numero_de_registre_national.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` component documentation.
