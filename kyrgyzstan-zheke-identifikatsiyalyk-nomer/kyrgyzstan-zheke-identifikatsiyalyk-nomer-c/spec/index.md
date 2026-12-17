# Spec: Personal Identification Number (PIN) (Kyrgyzstan) — C

- **Package**: `kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-c`
- **Source**: [`src/kyrgyzstan_zheke_identifikatsiyalyk_nomer.c`](../src/kyrgyzstan_zheke_identifikatsiyalyk_nomer.c)
- **Status**: implemented
- **Twin**: the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)) |
| ISO 3166 code | `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Check digit | none published |

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

Where a person finds it: Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Normalization

### `size_t kyrgyzstan_zheke_identifikatsiyalyk_nomer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `21501199010012` | `21501199010012` |

## Contract

### `kyrgyzstan_zheke_identifikatsiyalyk_nomer_result kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.
- The rules are tried in this order and the first broken is returned:

1. `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH`: too few or too many characters once separators are removed.
3. `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK`, `Err(Error::K)` ↔ `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_K`).

- `kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate` returns `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS`.
- `kyrgyzstan_zheke_identifikatsiyalyk_nomer_is_valid(x)` is true exactly when `kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate(x)` is `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK`.
- `kyrgyzstan_zheke_identifikatsiyalyk_nomer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `kyrgyzstan_zheke_identifikatsiyalyk_nomer_parse(x, &v)` returns what `kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate(x)` returns; on `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `kyrgyzstan_zheke_identifikatsiyalyk_nomer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH` | `the wrong number of characters` | yes |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE` | `an embedded date that is not a real calendar date` | yes |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `21501199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` |
| `2150119901001` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH` |
| `01501199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE` |
| `23002199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE` |
| `12902200050011` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` |
| `§1501199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS` |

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
2. the code in `src/kyrgyzstan_zheke_identifikatsiyalyk_nomer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` component documentation.
