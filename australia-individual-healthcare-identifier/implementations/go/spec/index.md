# Spec: Individual Healthcare Identifier (IHI) (Australia) — Go

- **Package**: `github.com/publicprojects-io/australia-individual-healthcare-identifier/implementations/go`
- **Source**: [`australia_individual_healthcare_identifier.go`](../australia_individual_healthcare_identifier.go)
- **Status**: implemented
- **Twin**: the Rust crate `australia-individual-healthcare-identifier`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `australia-individual-healthcare-identifier` components and validator; [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)

This file is the contract for the package and the source of truth. Where the code, the
Go doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Australia |
| ISO 3166 code | `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes |

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

Where a person finds it: Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Normalization

### `Compact(value string) string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never panics.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `8003 6087 6543 2109` | `8003608765432109` |

## Contract

### `Validate(value string) error`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`).

- `Validate` returns either `nil` or an `ErrorKind` value.
- `IsValid(x)` is true exactly when `Validate(x)` is nil.
- `Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `AustraliaIndividualHealthcareIdentifier` holding `Compact(x)`.
- `AustraliaIndividualHealthcareIdentifier.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.
- The zero `AustraliaIndividualHealthcareIdentifier` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | yes |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `nil` |
| `800360876543210` | `australia_individual_healthcare_identifier.Length` |
| `0003608765432109` | `australia_individual_healthcare_identifier.Structure` |
| `8003600765432109` | `australia_individual_healthcare_identifier.Checksum` |
| `§003 6087 6543 2109` | `australia_individual_healthcare_identifier.Characters` |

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
2. the code in `australia_individual_healthcare_identifier.go`, and the Rust twin's;
3. the Go doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` component documentation.
