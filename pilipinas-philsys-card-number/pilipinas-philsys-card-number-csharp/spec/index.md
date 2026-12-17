# Spec: PhilSys Card Number (PCN) (Philippines) — C#

- **Package**: `PublicProjects.PilipinasPhilsysCardNumber`
- **Source**: [`src/PublicProjects.PilipinasPhilsysCardNumber/PilipinasPhilsysCardNumber.cs`](../src/PublicProjects.PilipinasPhilsysCardNumber/PilipinasPhilsysCardNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `pilipinas-philsys-card-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `pilipinas-philsys-card-number` components and validator; [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `PilipinasPhilsysCardNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1234-5678-9012-3456` | `1234567890123456` |

## Contract

### `PilipinasPhilsysCardNumber.Validate(string value) : PilipinasPhilsysCardNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.
- The rules are tried in this order and the first broken is returned:

1. `PilipinasPhilsysCardNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PilipinasPhilsysCardNumberError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `PilipinasPhilsysCardNumberError.K`).

- `PilipinasPhilsysCardNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `PilipinasPhilsysCardNumber.Parse(x)` throws `PilipinasPhilsysCardNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `PilipinasPhilsysCardNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PilipinasPhilsysCardNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `PilipinasPhilsysCardNumberError.Length` | `the wrong number of characters` | yes |
| `PilipinasPhilsysCardNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `PilipinasPhilsysCardNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `PilipinasPhilsysCardNumberError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234-5678-9012-3456` | `null` |
| `123456789012` | `PilipinasPhilsysCardNumberError.Length` |
| `§234-5678-9012-3456` | `PilipinasPhilsysCardNumberError.Characters` |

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
2. the code in `src/PublicProjects.PilipinasPhilsysCardNumber/PilipinasPhilsysCardNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` component documentation.
