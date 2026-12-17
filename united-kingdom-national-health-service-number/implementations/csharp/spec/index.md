# Spec: National Health Service (NHS) Number (United Kingdom) — C#

- **Package**: `PublicProjects.UnitedKingdomNationalHealthServiceNumber`
- **Source**: [`src/PublicProjects.UnitedKingdomNationalHealthServiceNumber/UnitedKingdomNationalHealthServiceNumber.cs`](../src/PublicProjects.UnitedKingdomNationalHealthServiceNumber/UnitedKingdomNationalHealthServiceNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-health-service-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-health-service-number` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United Kingdom |
| ISO 3166 code | `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes |

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

Where a person finds it: NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Normalization

### `UnitedKingdomNationalHealthServiceNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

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

### `UnitedKingdomNationalHealthServiceNumber.Validate(string value) : UnitedKingdomNationalHealthServiceNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `UnitedKingdomNationalHealthServiceNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UnitedKingdomNationalHealthServiceNumberError.Length`: too few or too many characters once separators are removed.
3. `UnitedKingdomNationalHealthServiceNumberError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `UnitedKingdomNationalHealthServiceNumberError.K`).

- `UnitedKingdomNationalHealthServiceNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `UnitedKingdomNationalHealthServiceNumber.Parse(x)` throws `UnitedKingdomNationalHealthServiceNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `UnitedKingdomNationalHealthServiceNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UnitedKingdomNationalHealthServiceNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `UnitedKingdomNationalHealthServiceNumberError.Length` | `the wrong number of characters` | yes |
| `UnitedKingdomNationalHealthServiceNumberError.Checksum` | `the check digit or check letter does not match` | yes |
| `UnitedKingdomNationalHealthServiceNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `UnitedKingdomNationalHealthServiceNumberError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `943 476 5960` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `943 476 591` | `UnitedKingdomNationalHealthServiceNumberError.Length` |
| `943 476 59190` | `UnitedKingdomNationalHealthServiceNumberError.Length` |
| `943 476 591X` | `UnitedKingdomNationalHealthServiceNumberError.Characters` |
| (empty string) | `UnitedKingdomNationalHealthServiceNumberError.Characters` |
| `9434765080` | `null` |
| `9434765030` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `9434765918` | `UnitedKingdomNationalHealthServiceNumberError.Checksum` |
| `§43 476 5919` | `UnitedKingdomNationalHealthServiceNumberError.Characters` |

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
2. the code in `src/PublicProjects.UnitedKingdomNationalHealthServiceNumber/UnitedKingdomNationalHealthServiceNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` component documentation.
