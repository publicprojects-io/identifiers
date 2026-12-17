# Spec: National Code (Iran) — JavaScript

- **Package**: `@publicprojects/iran-kod-e-melli-with-javascript`
- **Source**: [`src/index.js`](../src/index.js)
- **Status**: implemented
- **Twin**: the Rust crate `iran-kod-e-melli`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `iran-kod-e-melli` components and validator; [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
JSDoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Iran (ایران (Īrān)) |
| ISO 3166 code | `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes |

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

Where a person finds it: Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `0499370899` | `0499370899` |

## Contract

### `validate(value: string): ValidationResult`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).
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
- `IranKodEMelli.parse(x)` throws `IdentifierError` with `kind === e` exactly when `validate(x)` is `{ valid: false, error: e }`; otherwise it holds `compact(x)`. `IranKodEMelli.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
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
| `0499370899` | `{ valid: true }` |
| `0499370898` | `{ valid: false, error: "Checksum" }` |
| `1111111111` | `{ valid: false, error: "Structure" }` |
| `049937089` | `{ valid: false, error: "Length" }` |
| `049937089x` | `{ valid: false, error: "Characters" }` |
| `0499370090` | `{ valid: true }` |
| `0499370041` | `{ valid: true }` |
| `0499370890` | `{ valid: false, error: "Checksum" }` |
| `§499370899` | `{ valid: false, error: "Characters" }` |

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

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` component documentation.
