# Spec: Citizen Identification Number (CCCD) (Viet Nam) — Ruby

- **Package**: `publicprojects-viet-nam-can-cuoc-cong-dan`
- **Source**: [`lib/publicprojects/viet_nam_can_cuoc_cong_dan.rb`](../lib/publicprojects/viet_nam_can_cuoc_cong_dan.rb)
- **Status**: implemented
- **Twin**: the Rust crate `viet-nam-can-cuoc-cong-dan`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `viet-nam-can-cuoc-cong-dan` components and validator; [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
YARD documentation comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `PublicProjects::VietNamCanCuocCongDan.compact(value) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `String`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `001 0 80 123456` | `001080123456` |

## Contract

### `PublicProjects::VietNamCanCuocCongDan.validate(value) -> Symbol or nil`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `:characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `:length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::Checksum)` ↔ `:checksum`, and likewise for each kind).

- `valid?(x)` is true exactly when `validate(x)` is `nil`.
- `Identifier.parse(x)` (and `Identifier.new(x)`) raises `Error` with `#kind == k` exactly when `validate(x)` is `k`; otherwise it holds `compact(x)`.
- `Identifier.try_parse(x)` is `nil` exactly when `parse` would raise.
- `#value` and `#to_s` give the compact form; `==`, `eql?`, `hash` and `<=>` use it. Instances are frozen.
- A value that is not a `String` raises `TypeError` from every function. A `String` in any encoding, valid or not, never raises.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `:characters` | `characters that cannot appear in this identifier` | yes |
| `:length` | `the wrong number of characters` | yes |
| `:checksum` | `the check digit or check letter does not match` | no |
| `:date` | `an embedded date that is not a real calendar date` | no |
| `:structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `001 0 80 123456` | `nil` |
| `00108012345` | `:length` |
| `§01 0 80 123456` | `:characters` |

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
2. the code in `lib/publicprojects/viet_nam_can_cuoc_cong_dan.rb`, and the Rust twin's;
3. the YARD documentation comments and the README;
4. the tests, including the worked examples table above.

## References

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` component documentation.
