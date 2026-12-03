# Spec: National Insurance Number (NINO) (United Kingdom) — Swift

- **Package**: `united-kingdom-national-insurance-number-with-swift`
- **Source**: [`Sources/PublicProjectsUnitedKingdomNationalInsuranceNumber/UnitedKingdomNationalInsuranceNumber.swift`](../Sources/PublicProjectsUnitedKingdomNationalInsuranceNumber/UnitedKingdomNationalInsuranceNumber.swift)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-insurance-number` components and validator; [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `UnitedKingdomNationalInsuranceNumber.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `AB 12 34 56 C` | `AB123456C` |

## Contract

### `UnitedKingdomNationalInsuranceNumber.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.
3. `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `UnitedKingdomNationalInsuranceNumber` holding `compact(x)`. `UnitedKingdomNationalInsuranceNumber(x)` is `nil` exactly when `parse(x)` throws.
- `UnitedKingdomNationalInsuranceNumber.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | no |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `nil` |
| `JG103759A` | `nil` |
| `DA123456C` | `.structure` |
| `AO123456C` | `.structure` |
| `BG123456C` | `.structure` |
| `ZZ123456C` | `.structure` |
| `AB123456E` | `.structure` |
| `AB12345C` | `.length` |
| `AB123456A` | `nil` |
| `§B 12 34 56 C` | `.characters` |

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
2. the code in `Sources/PublicProjectsUnitedKingdomNationalInsuranceNumber/UnitedKingdomNationalInsuranceNumber.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` component documentation.
