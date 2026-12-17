# Spec: Individual Health Identifier (IHI) (Eire) — Go

- **Package**: `github.com/publicprojects-io/eire-individual-health-identifier/implementations/go`
- **Source**: [`eire_individual_health_identifier.go`](../eire_individual_health_identifier.go)
- **Status**: implemented
- **Twin**: the Rust crate `eire-individual-health-identifier`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `eire-individual-health-identifier` components and validator; [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)

This file is the contract for the package and the source of truth. Where the code, the
Go doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Eire (Éire / Eire) |
| ISO 3166 code | `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published |

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

Where a person finds it: HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Normalization

### `Compact(value string) string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never panics.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1234567890` | `1234567890` |

## Contract

### `Validate(value string) error`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits. The Health Service Executive does not publish a check algorithm.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`).

- `Validate` returns either `nil` or an `ErrorKind` value.
- `IsValid(x)` is true exactly when `Validate(x)` is nil.
- `Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `EireIndividualHealthIdentifier` holding `Compact(x)`.
- `EireIndividualHealthIdentifier.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.
- The zero `EireIndividualHealthIdentifier` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | no |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1234567890` | `nil` |
| `123456789` | `eire_individual_health_identifier.Length` |
| `§234567890` | `eire_individual_health_identifier.Characters` |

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
2. the code in `eire_individual_health_identifier.go`, and the Rust twin's;
3. the Go doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` component documentation.
