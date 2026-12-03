# Spec: Community Health Index (CHI) Number (Scotland) — Swift

- **Package**: `alba-community-health-index-with-swift`
- **Source**: [`Sources/PublicProjectsAlbaCommunityHealthIndex/AlbaCommunityHealthIndex.swift`](../Sources/PublicProjectsAlbaCommunityHealthIndex/AlbaCommunityHealthIndex.swift)
- **Status**: implemented
- **Twin**: the Rust crate `alba-community-health-index`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `alba-community-health-index` components and validator; [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Scotland (Alba) |
| ISO 3166 code | `GB-SCT` |
| Identifier | Community Health Index (CHI) Number |
| Native name | Community Health Index (CHI) Number |
| Check digit | yes |

Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check digit.

Where a person finds it: Printed on the NHS Scotland medical card, prescriptions, GP correspondence, hospital appointment letters, and the NHS Inform patient portal.

## Format

10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even female) + a Modulus-11 check digit.

## Normalization

### `AlbaCommunityHealthIndex.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `010180 1238` | `0101801238` |

## Contract

### `AlbaCommunityHealthIndex.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.
3. `.date`: the embedded date of birth is not a real calendar date.
4. `.checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `AlbaCommunityHealthIndex` holding `compact(x)`. `AlbaCommunityHealthIndex(x)` is `nil` exactly when `parse(x)` throws.
- `AlbaCommunityHealthIndex.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | yes |
| `.date` | `an embedded date that is not a real calendar date` | yes |
| `.structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `010180 1238` | `nil` |
| `0101801239` | `.checksum` |
| `3201801238` | `.date` |
| `010101001` | `.length` |
| `§10180 1238` | `.characters` |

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
2. the code in `Sources/PublicProjectsAlbaCommunityHealthIndex/AlbaCommunityHealthIndex.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)
- Lily Design System `alba-community-health-index-input` and `alba-community-health-index-view` component documentation.
