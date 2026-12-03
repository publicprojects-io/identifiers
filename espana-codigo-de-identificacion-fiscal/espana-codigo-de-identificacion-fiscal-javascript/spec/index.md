# Spec: Tax Identification Number (Spain) — JavaScript

- **Package**: `@publicprojects/espana-codigo-de-identificacion-fiscal-with-javascript`
- **Source**: [`src/index.js`](../src/index.js)
- **Status**: implemented
- **Twin**: the Rust crate `espana-codigo-de-identificacion-fiscal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `espana-codigo-de-identificacion-fiscal` components and validator; [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)

This file is the contract for the package and the source of truth. Where the code, the
JSDoc, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `12345678Z` | `12345678Z` |

## Contract

### `validate(value: string): ValidationResult`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.
3. `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

- `validate` returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`; `validate(x)` deep-equals `validate(compact(x))`.
- `isValid(x) === validate(x).valid`.
- `EspanaCodigoDeIdentificacionFiscal.parse(x)` throws `IdentifierError` with `kind === e` exactly when `validate(x)` is `{ valid: false, error: e }`; otherwise it holds `compact(x)`. `EspanaCodigoDeIdentificacionFiscal.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it. The constructor is private.
- `IdentifierError.message === ERROR_MESSAGES[kind]`.
- Every exported function throws `TypeError` when given a value that is not a string.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | yes |
| `"Date"` | `an embedded date that is not a real calendar date` | no |
| `"Structure"` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678Z` | `{ valid: true }` |
| `00000000T` | `{ valid: true }` |
| `00000022E` | `{ valid: true }` |
| `12345678A` | `{ valid: false, error: "Checksum" }` |
| `12345678U` | `{ valid: false, error: "Checksum" }` |
| `1234567Z` | `{ valid: false, error: "Length" }` |
| `12345678z` | `{ valid: false, error: "Characters" }` |
| `X2345678Z` | `{ valid: false, error: "Structure" }` |
| `99111222J` | `{ valid: true }` |
| `99111222M` | `{ valid: false, error: "Checksum" }` |
| `§2345678Z` | `{ valid: false, error: "Characters" }` |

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
2. the code in `src/index.js`, and the Rust twin's;
3. the JSDoc and the README;
4. the tests, including the worked examples table above.

## References

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` component documentation.
