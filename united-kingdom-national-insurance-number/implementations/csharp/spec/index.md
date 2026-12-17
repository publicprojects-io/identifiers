# Spec: National Insurance Number (NINO) (United Kingdom) — C#

- **Package**: `PublicProjects.UnitedKingdomNationalInsuranceNumber`
- **Source**: [`src/PublicProjects.UnitedKingdomNationalInsuranceNumber/UnitedKingdomNationalInsuranceNumber.cs`](../src/PublicProjects.UnitedKingdomNationalInsuranceNumber/UnitedKingdomNationalInsuranceNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-insurance-number` components and validator; [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United Kingdom |
| ISO 3166 code | `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published |

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

Where a person finds it: Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Normalization

### `UnitedKingdomNationalInsuranceNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `AB 12 34 56 C` | `AB123456C` |

## Contract

### `UnitedKingdomNationalInsuranceNumber.Validate(string value) : UnitedKingdomNationalInsuranceNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
- The rules are tried in this order and the first broken is returned:

1. `UnitedKingdomNationalInsuranceNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UnitedKingdomNationalInsuranceNumberError.Length`: too few or too many characters once separators are removed.
3. `UnitedKingdomNationalInsuranceNumberError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `UnitedKingdomNationalInsuranceNumberError.K`).

- `UnitedKingdomNationalInsuranceNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `UnitedKingdomNationalInsuranceNumber.Parse(x)` throws `UnitedKingdomNationalInsuranceNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `UnitedKingdomNationalInsuranceNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UnitedKingdomNationalInsuranceNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `UnitedKingdomNationalInsuranceNumberError.Length` | `the wrong number of characters` | yes |
| `UnitedKingdomNationalInsuranceNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `UnitedKingdomNationalInsuranceNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `UnitedKingdomNationalInsuranceNumberError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `null` |
| `JG103759A` | `null` |
| `DA123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `AO123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `BG123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `ZZ123456C` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `AB123456E` | `UnitedKingdomNationalInsuranceNumberError.Structure` |
| `AB12345C` | `UnitedKingdomNationalInsuranceNumberError.Length` |
| `AB123456A` | `null` |
| `§B 12 34 56 C` | `UnitedKingdomNationalInsuranceNumberError.Characters` |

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
2. the code in `src/PublicProjects.UnitedKingdomNationalInsuranceNumber/UnitedKingdomNationalInsuranceNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` component documentation.
