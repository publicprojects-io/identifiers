# Spec: Personal Code (Latvia) — TypeScript

- **Package**: `@publicprojects/latvija-personas-kods-with-typescript`
- **Module**: [`src/index.ts`](../src/index.ts)
- **Status**: implemented
- **Twin**: the Rust crate `latvija-personas-kods`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `latvija-personas-kods` components and validator; [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)

This file is the contract for the package and the source of truth. Where the code, the TSDoc,
the README or the tests disagree with it, this file wins: fix the other file, or change this
spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Latvia (Latvija) |
| ISO 3166 code | `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes |

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

Where a person finds it: Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `161175-19997` | `16117519997` |
| `161175-19998` | `16117519998` |
| `311175-19997` | `31117519997` |
| `161175-39997` | `16117539997` |
| `161175-1999` | `1611751999` |
| `161175-1999x` | `1611751999x` |
| `290200-20017` | `29020020017` |
| `290200-00017` | `29020000017` |

## Contract

### `validate(value: string): ValidationResult`

- Validates `compact(value)`; therefore `validate(x)` deep-equals `validate(compact(x))`.
- Returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`.
- Rules: Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `"Length"`: too few or too many characters once separators are removed.
3. `"Structure"`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `"Date"`: the embedded date of birth is not a real calendar date.
5. `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `{ valid: true }` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `{ valid: true }`, `Err(Error::K)` ↔ `{ valid: false, error: "K" }`).

### `isValid(value: string): boolean`

- `isValid(x) === validate(x).valid`.

### `LatvijaPersonasKods`

- `LatvijaPersonasKods.parse(x)` throws `IdentifierError` with `kind === e` iff `validate(x)` is
  `{ valid: false, error: e }`; otherwise it holds `compact(x)`.
- `LatvijaPersonasKods.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it.
- The constructor is private.

### `ErrorKind`, `ERROR_MESSAGES`, `IdentifierError`

| Kind | `ERROR_MESSAGES[kind]` | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | yes |
| `"Date"` | `an embedded date that is not a real calendar date` | yes |
| `"Structure"` | `a structural rule of the scheme is broken` | yes |

`IdentifierError.message === ERROR_MESSAGES[kind]`; neither carries any part of the input.

### Non-string input

Every exported function throws `TypeError` when given a value that is not a string.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | `validate` |
|---|---|
| `161175-19997` | `{ valid: true }` |
| `32123456789` | `{ valid: true }` |
| `161175-19998` | `{ valid: false, error: "Checksum" }` |
| `311175-19997` | `{ valid: false, error: "Date" }` |
| `161175-39997` | `{ valid: false, error: "Structure" }` |
| `161175-1999` | `{ valid: false, error: "Length" }` |
| `161175-1999x` | `{ valid: false, error: "Characters" }` |
| `32009999999` | `{ valid: true }` |
| `290200-20017` | `{ valid: true }` |
| `290200-00017` | `{ valid: false, error: "Date" }` |
| `§61175-19997` | `{ valid: false, error: "Characters" }` |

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` component documentation.
