# Spec: Italian Fiscal Code (CF) (Italy) — C

- **Package**: `italia-codice-fiscale-with-c`
- **Source**: [`src/italia_codice_fiscale.c`](../src/italia_codice_fiscale.c)
- **Status**: implemented
- **Twin**: the Rust crate `italia-codice-fiscale`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `italia-codice-fiscale` components and validator; [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Italy (Italia) |
| ISO 3166 code | `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes |

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

Where a person finds it: Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Normalization

### `size_t italia_codice_fiscale_compact(const char *value, char *out, size_t out_size)`

- The identifier as the validator reads it: separators removed (removes spaces only); nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `RSSMRA85T10A562S` | `RSSMRA85T10A562S` |

## Contract

### `italia_codice_fiscale_result italia_codice_fiscale_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.
- The rules are tried in this order and the first broken is returned:

1. `ITALIA_CODICE_FISCALE_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ITALIA_CODICE_FISCALE_LENGTH`: too few or too many characters once separators are removed.
3. `ITALIA_CODICE_FISCALE_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ITALIA_CODICE_FISCALE_DATE`: the embedded date of birth is not a real calendar date.
5. `ITALIA_CODICE_FISCALE_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `ITALIA_CODICE_FISCALE_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `ITALIA_CODICE_FISCALE_OK`, `Err(Error::K)` ↔ `ITALIA_CODICE_FISCALE_K`).

- `italia_codice_fiscale_validate` returns `ITALIA_CODICE_FISCALE_OK` (zero) or exactly one of the five error kinds; `NULL` gives `ITALIA_CODICE_FISCALE_CHARACTERS`.
- `italia_codice_fiscale_is_valid(x)` is true exactly when `italia_codice_fiscale_validate(x)` is `ITALIA_CODICE_FISCALE_OK`.
- `italia_codice_fiscale_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `italia_codice_fiscale_parse(x, &v)` returns what `italia_codice_fiscale_validate(x)` returns; on `ITALIA_CODICE_FISCALE_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `italia_codice_fiscale_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ITALIA_CODICE_FISCALE_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ITALIA_CODICE_FISCALE_LENGTH` | `the wrong number of characters` | yes |
| `ITALIA_CODICE_FISCALE_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ITALIA_CODICE_FISCALE_DATE` | `an embedded date that is not a real calendar date` | yes |
| `ITALIA_CODICE_FISCALE_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA85T10A562T` | `ITALIA_CODICE_FISCALE_CHECKSUM` |
| `RSSMRA85F10A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `RSSMRA85T32A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `1SSMRA85T10A562S` | `ITALIA_CODICE_FISCALE_STRUCTURE` |
| `RSSMRA85T10A562` | `ITALIA_CODICE_FISCALE_LENGTH` |
| `rssmra85t10a562s` | `ITALIA_CODICE_FISCALE_CHARACTERS` |
| `RSSMRA62B25E205I` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA62B25E205Y` | `ITALIA_CODICE_FISCALE_CHECKSUM` |
| `RSSMRA85T50A562W` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA85T10A56NH` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA85G10A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `RSSMRA85B70A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `RSSMRA85T101562S` | `ITALIA_CODICE_FISCALE_STRUCTURE` |
| `§SSMRA85T10A562S` | `ITALIA_CODICE_FISCALE_CHARACTERS` |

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
2. the code in `src/italia_codice_fiscale.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` component documentation.
