# Spec: Ayushman Bharat Health Account (ABHA) Number (India) — Zig

- **Package**: `bharat_ayushman_bharat_health_account_number`
- **Source**: [`src/root.zig`](../src/root.zig)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-ayushman-bharat-health-account-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-ayushman-bharat-health-account-number` components and validator; [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)

This file is the contract for the package and the source of truth. Where the code, the
doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published |

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

Where a person finds it: Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Normalization

### `fn compact(value: []const u8, out: []u8) []u8`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never fails, given a buffer of `compactBufferLen(value.len)` bytes.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `12-3456-7890-1234` | `12345678901234` |

## Contract

### `fn validate(value: []const u8) ?ErrorKind`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `.k`).

- `validate` returns either `null` or one `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `null`.
- `Identifier.parse(x)` returns the error of `validate(x).?.toError()` exactly when `validate(x)` is not `null`; otherwise an `Identifier` holding `compact(x)`.
- `Identifier.value()` is the compact form; two values are `eql` when their compact forms are equal.
- `ErrorKind.description()` gives the fixed description of the kind, never any part of the input.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | no |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `null` |
| `1234567890123` | `.length` |
| `§2-3456-7890-1234` | `.characters` |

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
2. the code in `src/root.zig`, and the Rust twin's;
3. the doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` component documentation.
