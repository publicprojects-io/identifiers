# Spec: Aadhaar (India) — C#

- **Package**: `PublicProjects.BharatAadhaar`
- **Source**: [`src/PublicProjects.BharatAadhaar/BharatAadhaar.cs`](../src/PublicProjects.BharatAadhaar/BharatAadhaar.cs)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-aadhaar`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-aadhaar` components and validator; [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Check digit | yes |

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

Where a person finds it: Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Normalization

### `BharatAadhaar.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `2341 2341 2346` | `234123412346` |
| `1341 2341 2346` | `134123412346` |
| `2341 2341 2345` | `234123412345` |

## Contract

### `BharatAadhaar.Validate(string value) : BharatAadhaarError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits, the first 2 to 9, the last a Verhoeff check digit.
- The rules are tried in this order and the first broken is returned:

1. `BharatAadhaarError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BharatAadhaarError.Length`: too few or too many characters once separators are removed.
3. `BharatAadhaarError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `BharatAadhaarError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `BharatAadhaarError.K`).

- `BharatAadhaar.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `BharatAadhaar.Parse(x)` throws `BharatAadhaarException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `BharatAadhaar.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BharatAadhaarError.Characters` | `characters that cannot appear in this identifier` | yes |
| `BharatAadhaarError.Length` | `the wrong number of characters` | yes |
| `BharatAadhaarError.Checksum` | `the check digit or check letter does not match` | yes |
| `BharatAadhaarError.Date` | `an embedded date that is not a real calendar date` | no |
| `BharatAadhaarError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `2341 2341 2346` | `null` |
| `2345678901` | `BharatAadhaarError.Length` |
| `23456789012x` | `BharatAadhaarError.Characters` |
| `1341 2341 2346` | `BharatAadhaarError.Structure` |
| `2341 2341 2345` | `BharatAadhaarError.Checksum` |
| `§341 2341 2346` | `BharatAadhaarError.Characters` |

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
2. the code in `src/PublicProjects.BharatAadhaar/BharatAadhaar.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` component documentation.
