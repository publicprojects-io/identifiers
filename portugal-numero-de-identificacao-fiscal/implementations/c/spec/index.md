# Spec: Tax Identification Number (NIF) (Portugal) — C

- **Package**: `portugal-numero-de-identificacao-fiscal-with-c`
- **Source**: [`src/portugal_numero_de_identificacao_fiscal.c`](../src/portugal_numero_de_identificacao_fiscal.c)
- **Status**: implemented
- **Twin**: the Rust crate `portugal-numero-de-identificacao-fiscal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `portugal-numero-de-identificacao-fiscal` components and validator; [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Portugal |
| ISO 3166 code | `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes |

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

Where a person finds it: Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Normalization

### `size_t portugal_numero_de_identificacao_fiscal_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `123456789` | `123456789` |

## Contract

### `portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.
- The rules are tried in this order and the first broken is returned:

1. `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH`: too few or too many characters once separators are removed.
3. `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK`, `Err(Error::K)` ↔ `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_K`).

- `portugal_numero_de_identificacao_fiscal_validate` returns `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` (zero) or exactly one of the five error kinds; `NULL` gives `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS`.
- `portugal_numero_de_identificacao_fiscal_is_valid(x)` is true exactly when `portugal_numero_de_identificacao_fiscal_validate(x)` is `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK`.
- `portugal_numero_de_identificacao_fiscal_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `portugal_numero_de_identificacao_fiscal_parse(x, &v)` returns what `portugal_numero_de_identificacao_fiscal_validate(x)` returns; on `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `portugal_numero_de_identificacao_fiscal_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH` | `the wrong number of characters` | yes |
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_DATE` | `an embedded date that is not a real calendar date` | no |
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123456789` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` |
| `123456788` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM` |
| `12345678` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH` |
| `12345678x` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` |
| `200000080` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` |
| `200000020` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` |
| `123456780` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM` |
| `§23456789` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` |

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
2. the code in `src/portugal_numero_de_identificacao_fiscal.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` component documentation.
