# Spec: National Insurance Number (NINO) (United Kingdom) — Java

- **Package**: `io.publicprojects:united-kingdom-national-insurance-number-with-java`
- **Source**: [`src/main/java/io/publicprojects/united_kingdom_national_insurance_number/UnitedKingdomNationalInsuranceNumber.java`](../src/main/java/io/publicprojects/united_kingdom_national_insurance_number/UnitedKingdomNationalInsuranceNumber.java)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-insurance-number` components and validator; [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `UnitedKingdomNationalInsuranceNumber.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `AB 12 34 56 C` | `AB123456C` |

## Contract

### `UnitedKingdomNationalInsuranceNumber.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `UnitedKingdomNationalInsuranceNumber.isValid(x)` is true exactly when `validate(x)` is empty.
- `UnitedKingdomNationalInsuranceNumber.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `UnitedKingdomNationalInsuranceNumber.tryParse(x)` is empty exactly when `parse` would throw.
- `value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | no |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `Optional.empty()` |
| `JG103759A` | `Optional.empty()` |
| `DA123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `AO123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `BG123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `ZZ123456C` | `Optional.of(ErrorKind.STRUCTURE)` |
| `AB123456E` | `Optional.of(ErrorKind.STRUCTURE)` |
| `AB12345C` | `Optional.of(ErrorKind.LENGTH)` |
| `AB123456A` | `Optional.empty()` |
| `§B 12 34 56 C` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/united_kingdom_national_insurance_number/UnitedKingdomNationalInsuranceNumber.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` component documentation.
