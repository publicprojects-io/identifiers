# Spec: Health and Care (H&C) Number (Tuaisceart Eireann) — C#

- **Package**: `PublicProjects.TuaisceartEireannHealthAndCareNumber`
- **Source**: [`src/PublicProjects.TuaisceartEireannHealthAndCareNumber/TuaisceartEireannHealthAndCareNumber.cs`](../src/PublicProjects.TuaisceartEireannHealthAndCareNumber/TuaisceartEireannHealthAndCareNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `tuaisceart-eireann-health-and-care-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `tuaisceart-eireann-health-and-care-number` components and validator; [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann) |
| ISO 3166 code | `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes |

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

Where a person finds it: HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Normalization

### `TuaisceartEireannHealthAndCareNumber.Compact(string value) : string`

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

### `TuaisceartEireannHealthAndCareNumber.Validate(string value) : TuaisceartEireannHealthAndCareNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `TuaisceartEireannHealthAndCareNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `TuaisceartEireannHealthAndCareNumberError.Length`: too few or too many characters once separators are removed.
3. `TuaisceartEireannHealthAndCareNumberError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `TuaisceartEireannHealthAndCareNumberError.K`).

- `TuaisceartEireannHealthAndCareNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `TuaisceartEireannHealthAndCareNumber.Parse(x)` throws `TuaisceartEireannHealthAndCareNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `TuaisceartEireannHealthAndCareNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `TuaisceartEireannHealthAndCareNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `TuaisceartEireannHealthAndCareNumberError.Length` | `the wrong number of characters` | yes |
| `TuaisceartEireannHealthAndCareNumberError.Checksum` | `the check digit or check letter does not match` | yes |
| `TuaisceartEireannHealthAndCareNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `TuaisceartEireannHealthAndCareNumberError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `TuaisceartEireannHealthAndCareNumberError.Checksum` |
| `943 476 5960` | `TuaisceartEireannHealthAndCareNumberError.Checksum` |
| `943 476 591` | `TuaisceartEireannHealthAndCareNumberError.Length` |
| `943 476 59190` | `TuaisceartEireannHealthAndCareNumberError.Length` |
| `943 476 591X` | `TuaisceartEireannHealthAndCareNumberError.Characters` |
| (empty string) | `TuaisceartEireannHealthAndCareNumberError.Characters` |
| `9434765080` | `null` |
| `9434765030` | `TuaisceartEireannHealthAndCareNumberError.Checksum` |
| `9434765918` | `TuaisceartEireannHealthAndCareNumberError.Checksum` |
| `§43 476 5919` | `TuaisceartEireannHealthAndCareNumberError.Characters` |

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
2. the code in `src/PublicProjects.TuaisceartEireannHealthAndCareNumber/TuaisceartEireannHealthAndCareNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` component documentation.
