# Spec: Citizen Identification Number (CCCD) (Viet Nam) — C#

- **Package**: `PublicProjects.VietNamCanCuocCongDan`
- **Source**: [`src/PublicProjects.VietNamCanCuocCongDan/VietNamCanCuocCongDan.cs`](../src/PublicProjects.VietNamCanCuocCongDan/VietNamCanCuocCongDan.cs)
- **Status**: implemented
- **Twin**: the Rust crate `viet-nam-can-cuoc-cong-dan`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `viet-nam-can-cuoc-cong-dan` components and validator; [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Viet Nam (Việt Nam) |
| ISO 3166 code | `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Check digit | none published |

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

Where a person finds it: Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

## Format

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

## Normalization

### `VietNamCanCuocCongDan.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `001 0 80 123456` | `001080123456` |

## Contract

### `VietNamCanCuocCongDan.Validate(string value) : VietNamCanCuocCongDanError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `VietNamCanCuocCongDanError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `VietNamCanCuocCongDanError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `VietNamCanCuocCongDanError.K`).

- `VietNamCanCuocCongDan.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `VietNamCanCuocCongDan.Parse(x)` throws `VietNamCanCuocCongDanException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `VietNamCanCuocCongDan.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `VietNamCanCuocCongDanError.Characters` | `characters that cannot appear in this identifier` | yes |
| `VietNamCanCuocCongDanError.Length` | `the wrong number of characters` | yes |
| `VietNamCanCuocCongDanError.Checksum` | `the check digit or check letter does not match` | no |
| `VietNamCanCuocCongDanError.Date` | `an embedded date that is not a real calendar date` | no |
| `VietNamCanCuocCongDanError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001 0 80 123456` | `null` |
| `00108012345` | `VietNamCanCuocCongDanError.Length` |
| `§01 0 80 123456` | `VietNamCanCuocCongDanError.Characters` |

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
2. the code in `src/PublicProjects.VietNamCanCuocCongDan/VietNamCanCuocCongDan.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` component documentation.
