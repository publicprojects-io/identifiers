# Spec: Health and Care (H&C) Number (Tuaisceart Eireann) — TypeScript

- **Package**: `@publicprojects/tuaisceart-eireann-health-and-care-number-with-typescript`
- **Module**: [`src/index.ts`](../src/index.ts)
- **Status**: implemented
- **Twin**: the Rust crate `tuaisceart-eireann-health-and-care-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `tuaisceart-eireann-health-and-care-number` components and validator; [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))

This file is the contract for the package and the source of truth. Where the code, the TSDoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann) |
| ISO 3166 code | `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes |

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

Where a person finds it: HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `943 476 5919` | `9434765919` |
| `943 476 5900` | `9434765900` |
| `999 999 9999` | `9999999999` |
| `943 476 5918` | `9434765918` |
| `943 476 5960` | `9434765960` |
| `943 476 591` | `943476591` |
| `943 476 59190` | `94347659190` |
| `943 476 591X` | `943476591X` |

## Contract

### `validate(value: string): ValidationResult`

- Validates `compact(value)`; therefore `validate(x)` deep-equals `validate(compact(x))`.
- Returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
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

### `TuaisceartEireannHealthAndCareNumber`

- `TuaisceartEireannHealthAndCareNumber.parse(x)` throws `IdentifierError` with `kind === e` iff `validate(x)` is
  `{ valid: false, error: e }`; otherwise it holds `compact(x)`.
- `TuaisceartEireannHealthAndCareNumber.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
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
| `943 476 5919` | `{ valid: true }` |
| `9434765919` | `{ valid: true }` |
| `943 476 5900` | `{ valid: true }` |
| `999 999 9999` | `{ valid: true }` |
| `943 476 5918` | `{ valid: false, error: "Checksum" }` |
| `943 476 5960` | `{ valid: false, error: "Checksum" }` |
| `943 476 591` | `{ valid: false, error: "Length" }` |
| `943 476 59190` | `{ valid: false, error: "Length" }` |
| `943 476 591X` | `{ valid: false, error: "Characters" }` |
| (empty string) | `{ valid: false, error: "Characters" }` |
| `9434765080` | `{ valid: true }` |
| `9434765030` | `{ valid: false, error: "Checksum" }` |
| `9434765918` | `{ valid: false, error: "Checksum" }` |
| `§43 476 5919` | `{ valid: false, error: "Characters" }` |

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

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` component documentation.
