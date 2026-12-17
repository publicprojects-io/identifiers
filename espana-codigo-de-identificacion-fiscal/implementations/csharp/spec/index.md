# Spec: Tax Identification Number (Spain) — C#

- **Package**: `PublicProjects.EspanaCodigoDeIdentificacionFiscal`
- **Source**: [`src/PublicProjects.EspanaCodigoDeIdentificacionFiscal/EspanaCodigoDeIdentificacionFiscal.cs`](../src/PublicProjects.EspanaCodigoDeIdentificacionFiscal/EspanaCodigoDeIdentificacionFiscal.cs)
- **Status**: implemented
- **Twin**: the Rust crate `espana-codigo-de-identificacion-fiscal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `espana-codigo-de-identificacion-fiscal` components and validator; [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Spain (España) |
| ISO 3166 code | `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes |

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

Where a person finds it: Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Normalization

### `EspanaCodigoDeIdentificacionFiscal.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `12345678Z` | `12345678Z` |

## Contract

### `EspanaCodigoDeIdentificacionFiscal.Validate(string value) : EspanaCodigoDeIdentificacionFiscalError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.
- The rules are tried in this order and the first broken is returned:

1. `EspanaCodigoDeIdentificacionFiscalError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `EspanaCodigoDeIdentificacionFiscalError.Length`: too few or too many characters once separators are removed.
3. `EspanaCodigoDeIdentificacionFiscalError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `EspanaCodigoDeIdentificacionFiscalError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `EspanaCodigoDeIdentificacionFiscalError.K`).

- `EspanaCodigoDeIdentificacionFiscal.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `EspanaCodigoDeIdentificacionFiscal.Parse(x)` throws `EspanaCodigoDeIdentificacionFiscalException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `EspanaCodigoDeIdentificacionFiscal.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `EspanaCodigoDeIdentificacionFiscalError.Characters` | `characters that cannot appear in this identifier` | yes |
| `EspanaCodigoDeIdentificacionFiscalError.Length` | `the wrong number of characters` | yes |
| `EspanaCodigoDeIdentificacionFiscalError.Checksum` | `the check digit or check letter does not match` | yes |
| `EspanaCodigoDeIdentificacionFiscalError.Date` | `an embedded date that is not a real calendar date` | no |
| `EspanaCodigoDeIdentificacionFiscalError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678Z` | `null` |
| `00000000T` | `null` |
| `00000022E` | `null` |
| `12345678A` | `EspanaCodigoDeIdentificacionFiscalError.Checksum` |
| `12345678U` | `EspanaCodigoDeIdentificacionFiscalError.Checksum` |
| `1234567Z` | `EspanaCodigoDeIdentificacionFiscalError.Length` |
| `12345678z` | `EspanaCodigoDeIdentificacionFiscalError.Characters` |
| `X2345678Z` | `EspanaCodigoDeIdentificacionFiscalError.Structure` |
| `99111222J` | `null` |
| `99111222M` | `EspanaCodigoDeIdentificacionFiscalError.Checksum` |
| `§2345678Z` | `EspanaCodigoDeIdentificacionFiscalError.Characters` |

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
2. the code in `src/PublicProjects.EspanaCodigoDeIdentificacionFiscal/EspanaCodigoDeIdentificacionFiscal.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` component documentation.
