# Spec: PhilSys Card Number (PCN) (Philippines) — JavaScript

- **Package**: `@publicprojects/pilipinas-philsys-card-number-with-javascript`
- **Source**: [`src/index.js`](../src/index.js)
- **Status**: implemented
- **Twin**: the Rust crate `pilipinas-philsys-card-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `pilipinas-philsys-card-number` components and validator; [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)

This file is the contract for the package and the source of truth. Where the code, the
JSDoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Philippines (Pilipinas) |
| ISO 3166 code | `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published |

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

Where a person finds it: Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

## Format

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `1234-5678-9012-3456` | `1234567890123456` |

## Contract

### `validate(value: string): ValidationResult`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

- `validate` returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`; `validate(x)` deep-equals `validate(compact(x))`.
- `isValid(x) === validate(x).valid`.
- `PilipinasPhilsysCardNumber.parse(x)` throws `IdentifierError` with `kind === e` exactly when `validate(x)` is `{ valid: false, error: e }`; otherwise it holds `compact(x)`. `PilipinasPhilsysCardNumber.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it. The constructor is private.
- `IdentifierError.message === ERROR_MESSAGES[kind]`.
- Every exported function throws `TypeError` when given a value that is not a string.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | no |
| `"Date"` | `an embedded date that is not a real calendar date` | no |
| `"Structure"` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234-5678-9012-3456` | `{ valid: true }` |
| `123456789012` | `{ valid: false, error: "Length" }` |
| `§234-5678-9012-3456` | `{ valid: false, error: "Characters" }` |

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

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` component documentation.
