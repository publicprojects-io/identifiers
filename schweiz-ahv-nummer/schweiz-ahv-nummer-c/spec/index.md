# Spec: Swiss Social Security Number (AHV/AVS Number) (Switzerland) — C

- **Package**: `schweiz-ahv-nummer-with-c`
- **Source**: [`src/schweiz_ahv_nummer.c`](../src/schweiz_ahv_nummer.c)
- **Status**: implemented
- **Twin**: the Rust crate `schweiz-ahv-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `schweiz-ahv-nummer` components and validator; [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera) |
| ISO 3166 code | `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes |

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

Where a person finds it: Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Normalization

### `size_t schweiz_ahv_nummer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `756.9217.0769.85` | `7569217076985` |
| `756.9217.0769.84` | `7569217076984` |
| `757.9217.0769.85` | `7579217076985` |
| `756.9217.0769.8` | `756921707698` |
| `756.9217.0769.8x` | `756921707698x` |
| `756.9217.0706.00` | `7569217070600` |
| `755.9217.0769.85` | `7559217076985` |

## Contract

### `schweiz_ahv_nummer_result schweiz_ahv_nummer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
- The rules are tried in this order and the first broken is returned:

1. `SCHWEIZ_AHV_NUMMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SCHWEIZ_AHV_NUMMER_LENGTH`: too few or too many characters once separators are removed.
3. `SCHWEIZ_AHV_NUMMER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SCHWEIZ_AHV_NUMMER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `SCHWEIZ_AHV_NUMMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `SCHWEIZ_AHV_NUMMER_OK`, `Err(Error::K)` ↔ `SCHWEIZ_AHV_NUMMER_K`).

- `schweiz_ahv_nummer_validate` returns `SCHWEIZ_AHV_NUMMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `SCHWEIZ_AHV_NUMMER_CHARACTERS`.
- `schweiz_ahv_nummer_is_valid(x)` is true exactly when `schweiz_ahv_nummer_validate(x)` is `SCHWEIZ_AHV_NUMMER_OK`.
- `schweiz_ahv_nummer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `schweiz_ahv_nummer_parse(x, &v)` returns what `schweiz_ahv_nummer_validate(x)` returns; on `SCHWEIZ_AHV_NUMMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `schweiz_ahv_nummer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SCHWEIZ_AHV_NUMMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `SCHWEIZ_AHV_NUMMER_LENGTH` | `the wrong number of characters` | yes |
| `SCHWEIZ_AHV_NUMMER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `SCHWEIZ_AHV_NUMMER_DATE` | `an embedded date that is not a real calendar date` | no |
| `SCHWEIZ_AHV_NUMMER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_OK` |
| `756.9217.0769.84` | `SCHWEIZ_AHV_NUMMER_CHECKSUM` |
| `757.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_STRUCTURE` |
| `756.9217.0769.8` | `SCHWEIZ_AHV_NUMMER_LENGTH` |
| `756.9217.0769.8x` | `SCHWEIZ_AHV_NUMMER_CHARACTERS` |
| `756.9217.0706.00` | `SCHWEIZ_AHV_NUMMER_OK` |
| `755.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_STRUCTURE` |
| `§56.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_CHARACTERS` |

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
2. the code in `src/schweiz_ahv_nummer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` component documentation.
