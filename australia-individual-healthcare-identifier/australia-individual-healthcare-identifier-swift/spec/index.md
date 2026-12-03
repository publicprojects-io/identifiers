# Spec: Individual Healthcare Identifier (IHI) (Australia) — Swift

- **Package**: `australia-individual-healthcare-identifier-with-swift`
- **Source**: [`Sources/PublicProjectsAustraliaIndividualHealthcareIdentifier/AustraliaIndividualHealthcareIdentifier.swift`](../Sources/PublicProjectsAustraliaIndividualHealthcareIdentifier/AustraliaIndividualHealthcareIdentifier.swift)
- **Status**: implemented
- **Twin**: the Rust crate `australia-individual-healthcare-identifier`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `australia-individual-healthcare-identifier` components and validator; [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `AustraliaIndividualHealthcareIdentifier.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `8003 6087 6543 2109` | `8003608765432109` |

## Contract

### `AustraliaIndividualHealthcareIdentifier.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.
3. `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `.checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `AustraliaIndividualHealthcareIdentifier` holding `compact(x)`. `AustraliaIndividualHealthcareIdentifier(x)` is `nil` exactly when `parse(x)` throws.
- `AustraliaIndividualHealthcareIdentifier.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | yes |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `nil` |
| `800360876543210` | `.length` |
| `0003608765432109` | `.structure` |
| `8003600765432109` | `.checksum` |
| `§003 6087 6543 2109` | `.characters` |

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
2. the code in `Sources/PublicProjectsAustraliaIndividualHealthcareIdentifier/AustraliaIndividualHealthcareIdentifier.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` component documentation.
