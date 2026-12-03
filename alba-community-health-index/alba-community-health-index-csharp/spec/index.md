# Spec: Community Health Index (CHI) Number (Scotland) — C#

- **Package**: `PublicProjects.AlbaCommunityHealthIndex`
- **Source**: [`src/PublicProjects.AlbaCommunityHealthIndex/AlbaCommunityHealthIndex.cs`](../src/PublicProjects.AlbaCommunityHealthIndex/AlbaCommunityHealthIndex.cs)
- **Status**: implemented
- **Twin**: the Rust crate `alba-community-health-index`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `alba-community-health-index` components and validator; [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `AlbaCommunityHealthIndex.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `010180 1238` | `0101801238` |

## Contract

### `AlbaCommunityHealthIndex.Validate(string value) : AlbaCommunityHealthIndexError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
- The rules are tried in this order and the first broken is returned:

1. `AlbaCommunityHealthIndexError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `AlbaCommunityHealthIndexError.Length`: too few or too many characters once separators are removed.
3. `AlbaCommunityHealthIndexError.Date`: the embedded date of birth is not a real calendar date.
4. `AlbaCommunityHealthIndexError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `AlbaCommunityHealthIndexError.K`).

- `AlbaCommunityHealthIndex.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `AlbaCommunityHealthIndex.Parse(x)` throws `AlbaCommunityHealthIndexException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `AlbaCommunityHealthIndex.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `AlbaCommunityHealthIndexError.Characters` | `characters that cannot appear in this identifier` | yes |
| `AlbaCommunityHealthIndexError.Length` | `the wrong number of characters` | yes |
| `AlbaCommunityHealthIndexError.Checksum` | `the check digit or check letter does not match` | yes |
| `AlbaCommunityHealthIndexError.Date` | `an embedded date that is not a real calendar date` | yes |
| `AlbaCommunityHealthIndexError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `010180 1238` | `null` |
| `0101801239` | `AlbaCommunityHealthIndexError.Checksum` |
| `3201801238` | `AlbaCommunityHealthIndexError.Date` |
| `010101001` | `AlbaCommunityHealthIndexError.Length` |
| `§10180 1238` | `AlbaCommunityHealthIndexError.Characters` |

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
2. the code in `src/PublicProjects.AlbaCommunityHealthIndex/AlbaCommunityHealthIndex.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)
- Lily Design System `alba-community-health-index-input` and `alba-community-health-index-view` component documentation.
