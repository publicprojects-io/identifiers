# Spec: National Identification Number (NIN) (Uganda) — C#

- **Package**: `PublicProjects.UgandaNationalIdentificationNumber`
- **Source**: [`src/PublicProjects.UgandaNationalIdentificationNumber/UgandaNationalIdentificationNumber.cs`](../src/PublicProjects.UgandaNationalIdentificationNumber/UgandaNationalIdentificationNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `uganda-national-identification-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `uganda-national-identification-number` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Uganda |
| ISO 3166 code | `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
| Check digit | none published |

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

Where a person finds it: Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Normalization

### `UgandaNationalIdentificationNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `CM90123456ABCD` | `CM90123456ABCD` |

## Contract

### `UgandaNationalIdentificationNumber.Validate(string value) : UgandaNationalIdentificationNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.
- The rules are tried in this order and the first broken is returned:

1. `UgandaNationalIdentificationNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UgandaNationalIdentificationNumberError.Length`: too few or too many characters once separators are removed.
3. `UgandaNationalIdentificationNumberError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `UgandaNationalIdentificationNumberError.K`).

- `UgandaNationalIdentificationNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `UgandaNationalIdentificationNumber.Parse(x)` throws `UgandaNationalIdentificationNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `UgandaNationalIdentificationNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UgandaNationalIdentificationNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `UgandaNationalIdentificationNumberError.Length` | `the wrong number of characters` | yes |
| `UgandaNationalIdentificationNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `UgandaNationalIdentificationNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `UgandaNationalIdentificationNumberError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `CM90123456ABCD` | `null` |
| `CM90123456ABC` | `UgandaNationalIdentificationNumberError.Length` |
| `C190123456ABCD` | `UgandaNationalIdentificationNumberError.Structure` |
| `CM9012345AABCD` | `UgandaNationalIdentificationNumberError.Structure` |
| `CF85012345678X` | `null` |
| `§M90123456ABCD` | `UgandaNationalIdentificationNumberError.Characters` |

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
2. the code in `src/PublicProjects.UgandaNationalIdentificationNumber/UgandaNationalIdentificationNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` component documentation.
