# Spec: Tax Identification Number (NIF) (Portugal) — TypeScript

- **Package**: `@publicprojects/portugal-numero-de-identificacao-fiscal-with-typescript`
- **Module**: [`src/index.ts`](../src/index.ts)
- **Status**: implemented
- **Twin**: the Rust crate `portugal-numero-de-identificacao-fiscal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `portugal-numero-de-identificacao-fiscal` components and validator; [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))

This file is the contract for the package and the source of truth. Where the code, the TSDoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others, and the Rust twin, into line in the same change.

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

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `123456789` | `123456789` |

## Contract

### `validate(value: string): ValidationResult`

- Validates `compact(value)`; therefore `validate(x)` deep-equals `validate(compact(x))`.
- Returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`.
- Rules: Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.
3. `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

### `isValid(value: string): boolean`

- `isValid(x) === validate(x).valid`.

### `PortugalNumeroDeIdentificacaoFiscal`

- `PortugalNumeroDeIdentificacaoFiscal.parse(x)` throws `IdentifierError` with `kind === e` iff `validate(x)` is
  `{ valid: false, error: e }`; otherwise it holds `compact(x)`.
- `PortugalNumeroDeIdentificacaoFiscal.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it.
- The constructor is private.

### `ErrorKind`, `ERROR_MESSAGES`, `IdentifierError`

| Kind | `ERROR_MESSAGES[kind]` | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | yes |
| `"Date"` | `an embedded date that is not a real calendar date` | no |
| `"Structure"` | `a structural rule of the scheme is broken` | no |

`IdentifierError.message === ERROR_MESSAGES[kind]`; neither carries any part of the input.

### Non-string input

Every exported function throws `TypeError` when given a value that is not a string.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | `validate` |
|---|---|
| `123456789` | `{ valid: true }` |
| `123456788` | `{ valid: false, error: "Checksum" }` |
| `12345678` | `{ valid: false, error: "Length" }` |
| `12345678x` | `{ valid: false, error: "Characters" }` |
| `200000080` | `{ valid: true }` |
| `200000020` | `{ valid: true }` |
| `123456780` | `{ valid: false, error: "Checksum" }` |
| `§23456789` | `{ valid: false, error: "Characters" }` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string throws, including empty strings, multi-byte characters at any position and
  strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/index.ts`, and the Rust twin's;
3. the TSDoc and the README;
4. the tests, including the worked examples table above.

## References

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` component documentation.
