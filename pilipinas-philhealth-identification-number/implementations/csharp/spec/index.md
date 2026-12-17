# Spec: PhilHealth Identification Number (PIN) (Philippines) — C#

- **Package**: `PublicProjects.PilipinasPhilhealthIdentificationNumber`
- **Source**: [`src/PublicProjects.PilipinasPhilhealthIdentificationNumber/PilipinasPhilhealthIdentificationNumber.cs`](../src/PublicProjects.PilipinasPhilhealthIdentificationNumber/PilipinasPhilhealthIdentificationNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `pilipinas-philhealth-identification-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `pilipinas-philhealth-identification-number` components and validator; [PhilHealth](https://en.wikipedia.org/wiki/PhilHealth)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Philippines (Pilipinas) |
| ISO 3166 code | `PH` |
| Identifier | PhilHealth Identification Number (PIN) |
| Native name | PhilHealth Identification Number (PIN) |
| Check digit | none published |

Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

Where a person finds it: Printed on the PhilHealth Member Data Record (MDR) and ID card, and shown in the PhilHealth mobile app and online member portal.

## Format

Twelve-digit number assigned by the Philippine Health Insurance Corporation (PhilHealth) to every enrolled member, commonly displayed grouped as NN-NNNNNNNNN-N. No published check-digit algorithm; correctness is confirmed against PhilHealth's own membership records.

## Normalization

### `PilipinasPhilhealthIdentificationNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `12-345678901-2` | `123456789012` |

## Contract

### `PilipinasPhilhealthIdentificationNumber.Validate(string value) : PilipinasPhilhealthIdentificationNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits. PhilHealth publishes no check-digit algorithm; a number is confirmed only against its membership records.
- The rules are tried in this order and the first broken is returned:

1. `PilipinasPhilhealthIdentificationNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PilipinasPhilhealthIdentificationNumberError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `PilipinasPhilhealthIdentificationNumberError.K`).

- `PilipinasPhilhealthIdentificationNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `PilipinasPhilhealthIdentificationNumber.Parse(x)` throws `PilipinasPhilhealthIdentificationNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `PilipinasPhilhealthIdentificationNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PilipinasPhilhealthIdentificationNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `PilipinasPhilhealthIdentificationNumberError.Length` | `the wrong number of characters` | yes |
| `PilipinasPhilhealthIdentificationNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `PilipinasPhilhealthIdentificationNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `PilipinasPhilhealthIdentificationNumberError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12-345678901-2` | `null` |
| `12345678901` | `PilipinasPhilhealthIdentificationNumberError.Length` |
| `§2-345678901-2` | `PilipinasPhilhealthIdentificationNumberError.Characters` |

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
2. the code in `src/PublicProjects.PilipinasPhilhealthIdentificationNumber/PilipinasPhilhealthIdentificationNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [PhilHealth](https://en.wikipedia.org/wiki/PhilHealth)
- Lily Design System `pilipinas-philhealth-identification-number-input` and `pilipinas-philhealth-identification-number-view` component documentation.
