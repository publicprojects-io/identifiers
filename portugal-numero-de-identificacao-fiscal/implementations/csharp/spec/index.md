# Spec: Tax Identification Number (NIF) (Portugal) — C#

- **Package**: `PublicProjects.PortugalNumeroDeIdentificacaoFiscal`
- **Source**: [`src/PublicProjects.PortugalNumeroDeIdentificacaoFiscal/PortugalNumeroDeIdentificacaoFiscal.cs`](../src/PublicProjects.PortugalNumeroDeIdentificacaoFiscal/PortugalNumeroDeIdentificacaoFiscal.cs)
- **Status**: implemented
- **Twin**: the Rust crate `portugal-numero-de-identificacao-fiscal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `portugal-numero-de-identificacao-fiscal` components and validator; [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `PortugalNumeroDeIdentificacaoFiscal.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `123456789` | `123456789` |

## Contract

### `PortugalNumeroDeIdentificacaoFiscal.Validate(string value) : PortugalNumeroDeIdentificacaoFiscalError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.
- The rules are tried in this order and the first broken is returned:

1. `PortugalNumeroDeIdentificacaoFiscalError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PortugalNumeroDeIdentificacaoFiscalError.Length`: too few or too many characters once separators are removed.
3. `PortugalNumeroDeIdentificacaoFiscalError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `PortugalNumeroDeIdentificacaoFiscalError.K`).

- `PortugalNumeroDeIdentificacaoFiscal.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `PortugalNumeroDeIdentificacaoFiscal.Parse(x)` throws `PortugalNumeroDeIdentificacaoFiscalException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `PortugalNumeroDeIdentificacaoFiscal.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PortugalNumeroDeIdentificacaoFiscalError.Characters` | `characters that cannot appear in this identifier` | yes |
| `PortugalNumeroDeIdentificacaoFiscalError.Length` | `the wrong number of characters` | yes |
| `PortugalNumeroDeIdentificacaoFiscalError.Checksum` | `the check digit or check letter does not match` | yes |
| `PortugalNumeroDeIdentificacaoFiscalError.Date` | `an embedded date that is not a real calendar date` | no |
| `PortugalNumeroDeIdentificacaoFiscalError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123456789` | `null` |
| `123456788` | `PortugalNumeroDeIdentificacaoFiscalError.Checksum` |
| `12345678` | `PortugalNumeroDeIdentificacaoFiscalError.Length` |
| `12345678x` | `PortugalNumeroDeIdentificacaoFiscalError.Characters` |
| `200000080` | `null` |
| `200000020` | `null` |
| `123456780` | `PortugalNumeroDeIdentificacaoFiscalError.Checksum` |
| `§23456789` | `PortugalNumeroDeIdentificacaoFiscalError.Characters` |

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
2. the code in `src/PublicProjects.PortugalNumeroDeIdentificacaoFiscal/PortugalNumeroDeIdentificacaoFiscal.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` component documentation.
