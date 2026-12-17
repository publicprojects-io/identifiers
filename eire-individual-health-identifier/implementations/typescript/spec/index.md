# Spec: Individual Health Identifier (IHI) (Eire) — TypeScript

- **Package**: `@publicprojects/eire-individual-health-identifier-with-typescript`
- **Module**: [`src/index.ts`](../src/index.ts)
- **Status**: implemented
- **Twin**: the Rust crate `eire-individual-health-identifier`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `eire-individual-health-identifier` components and validator; [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)

This file is the contract for the package and the source of truth. Where the code, the TSDoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Eire (Éire / Eire) |
| ISO 3166 code | `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published |

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

Where a person finds it: HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `1234567890` | `1234567890` |

## Contract

### `validate(value: string): ValidationResult`

- Validates `compact(value)`; therefore `validate(x)` deep-equals `validate(compact(x))`.
- Returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`.
- Rules: Ten digits. The Health Service Executive does not publish a check algorithm.
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

### `isValid(value: string): boolean`

- `isValid(x) === validate(x).valid`.

### `EireIndividualHealthIdentifier`

- `EireIndividualHealthIdentifier.parse(x)` throws `IdentifierError` with `kind === e` iff `validate(x)` is
  `{ valid: false, error: e }`; otherwise it holds `compact(x)`.
- `EireIndividualHealthIdentifier.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it.
- The constructor is private.

### `ErrorKind`, `ERROR_MESSAGES`, `IdentifierError`

| Kind | `ERROR_MESSAGES[kind]` | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | no |
| `"Date"` | `an embedded date that is not a real calendar date` | no |
| `"Structure"` | `a structural rule of the scheme is broken` | no |

`IdentifierError.message === ERROR_MESSAGES[kind]`; neither carries any part of the input.

### Non-string input

Every exported function throws `TypeError` when given a value that is not a string.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | `validate` |
|---|---|
| `1234567890` | `{ valid: true }` |
| `123456789` | `{ valid: false, error: "Length" }` |
| `§234567890` | `{ valid: false, error: "Characters" }` |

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` component documentation.
