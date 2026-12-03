# Spec: Social Security Number (SSN) (United States) — TypeScript

- **Package**: `@publicprojects/united-states-social-security-number-with-typescript`
- **Module**: [`src/index.ts`](../src/index.ts)
- **Status**: implemented
- **Twin**: the Rust crate `united-states-social-security-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-states-social-security-number` components and validator; [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)

This file is the contract for the package and the source of truth. Where the code, the TSDoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United States |
| ISO 3166 code | `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published |

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

Where a person finds it: Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `123-45-6789` | `123456789` |
| `899-99-9999` | `899999999` |
| `000-12-3456` | `000123456` |
| `666-12-3456` | `666123456` |
| `900-12-3456` | `900123456` |
| `123-00-6789` | `123006789` |
| `123-45-0000` | `123450000` |
| `123-45-678` | `12345678` |
| `123-45-678x` | `12345678x` |
| `000-45-6789` | `000456789` |
| `666-45-6789` | `666456789` |
| `900-45-6789` | `900456789` |

## Contract

### `validate(value: string): ValidationResult`

- Validates `compact(value)`; therefore `validate(x)` deep-equals `validate(compact(x))`.
- Returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`.
- Rules: Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.
3. `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

### `isValid(value: string): boolean`

- `isValid(x) === validate(x).valid`.

### `UnitedStatesSocialSecurityNumber`

- `UnitedStatesSocialSecurityNumber.parse(x)` throws `IdentifierError` with `kind === e` iff `validate(x)` is
  `{ valid: false, error: e }`; otherwise it holds `compact(x)`.
- `UnitedStatesSocialSecurityNumber.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it.
- The constructor is private.

### `ErrorKind`, `ERROR_MESSAGES`, `IdentifierError`

| Kind | `ERROR_MESSAGES[kind]` | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | no |
| `"Date"` | `an embedded date that is not a real calendar date` | no |
| `"Structure"` | `a structural rule of the scheme is broken` | yes |

`IdentifierError.message === ERROR_MESSAGES[kind]`; neither carries any part of the input.

### Non-string input

Every exported function throws `TypeError` when given a value that is not a string.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | `validate` |
|---|---|
| `123-45-6789` | `{ valid: true }` |
| `899-99-9999` | `{ valid: true }` |
| `000-12-3456` | `{ valid: false, error: "Structure" }` |
| `666-12-3456` | `{ valid: false, error: "Structure" }` |
| `900-12-3456` | `{ valid: false, error: "Structure" }` |
| `123-00-6789` | `{ valid: false, error: "Structure" }` |
| `123-45-0000` | `{ valid: false, error: "Structure" }` |
| `123-45-678` | `{ valid: false, error: "Length" }` |
| `123-45-678x` | `{ valid: false, error: "Characters" }` |
| `000-45-6789` | `{ valid: false, error: "Structure" }` |
| `666-45-6789` | `{ valid: false, error: "Structure" }` |
| `900-45-6789` | `{ valid: false, error: "Structure" }` |
| `§23-45-6789` | `{ valid: false, error: "Characters" }` |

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` component documentation.
