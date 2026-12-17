# Spec: Civil ID Number (Kuwait) — JavaScript

- **Package**: `@publicprojects/al-kuwayt-al-raqm-al-madani-with-javascript`
- **Source**: [`src/index.js`](../src/index.js)
- **Status**: implemented
- **Twin**: the Rust crate `al-kuwayt-al-raqm-al-madani`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `al-kuwayt-al-raqm-al-madani` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
JSDoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)) |
| ISO 3166 code | `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes |

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

Where a person finds it: Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Normalization

### `compact(value: string): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `TypeError` only for a non-string.
- Idempotent: `compact(compact(x)) === compact(x)`.

| Input | `compact` |
|---|---|
| `290011501239` | `290011501239` |

## Contract

### `validate(value: string): ValidationResult`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.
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

- `validate` returns `{ valid: true }`, or `{ valid: false, error }` with `error` an `ErrorKind`; `validate(x)` deep-equals `validate(compact(x))`.
- `isValid(x) === validate(x).valid`.
- `AlKuwaytAlRaqmAlMadani.parse(x)` throws `IdentifierError` with `kind === e` exactly when `validate(x)` is `{ valid: false, error: e }`; otherwise it holds `compact(x)`. `AlKuwaytAlRaqmAlMadani.tryParse(x)` returns `undefined` exactly when `parse` would throw `IdentifierError`.
- `value`, `toString()` and `toJSON()` give the compact form; `equals` compares it. The constructor is private.
- `IdentifierError.message === ERROR_MESSAGES[kind]`.
- Every exported function throws `TypeError` when given a value that is not a string.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `"Characters"` | `characters that cannot appear in this identifier` | yes |
| `"Length"` | `the wrong number of characters` | yes |
| `"Checksum"` | `the check digit or check letter does not match` | yes |
| `"Date"` | `an embedded date that is not a real calendar date` | yes |
| `"Structure"` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `290011501239` | `{ valid: true }` |
| `29001150123` | `{ valid: false, error: "Length" }` |
| `190011501239` | `{ valid: false, error: "Structure" }` |
| `290013501239` | `{ valid: false, error: "Date" }` |
| `290011501238` | `{ valid: false, error: "Checksum" }` |
| `290011501247` | `{ valid: true }` |
| `000000000027` | `{ valid: false, error: "Structure" }` |
| `§90011501239` | `{ valid: false, error: "Characters" }` |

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` component documentation.
