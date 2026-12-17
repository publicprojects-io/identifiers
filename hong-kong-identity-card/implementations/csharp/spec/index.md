# Spec: Hong Kong Identity Card Number (Hong Kong) — C#

- **Package**: `PublicProjects.HongKongIdentityCard`
- **Source**: [`src/PublicProjects.HongKongIdentityCard/HongKongIdentityCard.cs`](../src/PublicProjects.HongKongIdentityCard/HongKongIdentityCard.cs)
- **Status**: implemented
- **Twin**: the Rust crate `hong-kong-identity-card`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `hong-kong-identity-card` components and validator; [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)) |
| ISO 3166 code | `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes |

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

Where a person finds it: Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Normalization

### `HongKongIdentityCard.Compact(string value) : string`

- The identifier as the validator reads it: separators removed (also removes the brackets around the check digit); nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `A123456(3)` | `A1234563` |
| `A123456(4)` | `A1234564` |
| `123456AB(3)` | `123456AB3` |
| `A12345(3)` | `A123453` |
| `a123456(3)` | `a1234563` |
| `AB123402(A)` | `AB123402A` |
| `A123404(0)` | `A1234040` |
| `ABC12345(6)` | `ABC123456` |
| `A123456(B)` | `A123456B` |

## Contract

### `HongKongIdentityCard.Validate(string value) : HongKongIdentityCardError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).
- The rules are tried in this order and the first broken is returned:

1. `HongKongIdentityCardError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `HongKongIdentityCardError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
3. `HongKongIdentityCardError.Length`: too few or too many characters once separators are removed.
4. `HongKongIdentityCardError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `HongKongIdentityCardError.K`).

- `HongKongIdentityCard.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `HongKongIdentityCard.Parse(x)` throws `HongKongIdentityCardException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `HongKongIdentityCard.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `HongKongIdentityCardError.Characters` | `characters that cannot appear in this identifier` | yes |
| `HongKongIdentityCardError.Length` | `the wrong number of characters` | yes |
| `HongKongIdentityCardError.Checksum` | `the check digit or check letter does not match` | yes |
| `HongKongIdentityCardError.Date` | `an embedded date that is not a real calendar date` | no |
| `HongKongIdentityCardError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `A123456(3)` | `null` |
| `A1234563` | `null` |
| `A123456(4)` | `HongKongIdentityCardError.Checksum` |
| `123456AB(3)` | `HongKongIdentityCardError.Structure` |
| `A12345(3)` | `HongKongIdentityCardError.Length` |
| `a123456(3)` | `HongKongIdentityCardError.Characters` |
| `AB123402(A)` | `null` |
| `A123404(0)` | `null` |
| `ABC12345(6)` | `HongKongIdentityCardError.Structure` |
| `A123456(B)` | `HongKongIdentityCardError.Structure` |
| `§123456(3)` | `HongKongIdentityCardError.Characters` |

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
2. the code in `src/PublicProjects.HongKongIdentityCard/HongKongIdentityCard.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` component documentation.
