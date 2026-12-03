# Spec: National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) — C#

- **Package**: `PublicProjects.SingaporeNationalRegistrationIdentityCard`
- **Source**: [`src/PublicProjects.SingaporeNationalRegistrationIdentityCard/SingaporeNationalRegistrationIdentityCard.cs`](../src/PublicProjects.SingaporeNationalRegistrationIdentityCard/SingaporeNationalRegistrationIdentityCard.cs)
- **Status**: implemented
- **Twin**: the Rust crate `singapore-national-registration-identity-card`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `singapore-national-registration-identity-card` components and validator; [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Singapore |
| ISO 3166 code | `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes |

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

Where a person finds it: Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Normalization

### `SingaporeNationalRegistrationIdentityCard.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `S1234567D` | `S1234567D` |

## Contract

### `SingaporeNationalRegistrationIdentityCard.Validate(string value) : SingaporeNationalRegistrationIdentityCardError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
- The rules are tried in this order and the first broken is returned:

1. `SingaporeNationalRegistrationIdentityCardError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SingaporeNationalRegistrationIdentityCardError.Length`: too few or too many characters once separators are removed.
3. `SingaporeNationalRegistrationIdentityCardError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SingaporeNationalRegistrationIdentityCardError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `SingaporeNationalRegistrationIdentityCardError.K`).

- `SingaporeNationalRegistrationIdentityCard.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `SingaporeNationalRegistrationIdentityCard.Parse(x)` throws `SingaporeNationalRegistrationIdentityCardException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `SingaporeNationalRegistrationIdentityCard.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SingaporeNationalRegistrationIdentityCardError.Characters` | `characters that cannot appear in this identifier` | yes |
| `SingaporeNationalRegistrationIdentityCardError.Length` | `the wrong number of characters` | yes |
| `SingaporeNationalRegistrationIdentityCardError.Checksum` | `the check digit or check letter does not match` | yes |
| `SingaporeNationalRegistrationIdentityCardError.Date` | `an embedded date that is not a real calendar date` | no |
| `SingaporeNationalRegistrationIdentityCardError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `S1234567D` | `null` |
| `T1234567J` | `null` |
| `F1234567N` | `null` |
| `G1234567X` | `null` |
| `S1234567` | `SingaporeNationalRegistrationIdentityCardError.Length` |
| `01234567D` | `SingaporeNationalRegistrationIdentityCardError.Structure` |
| `F1234567D` | `SingaporeNationalRegistrationIdentityCardError.Checksum` |
| `§1234567D` | `SingaporeNationalRegistrationIdentityCardError.Characters` |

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
2. the code in `src/PublicProjects.SingaporeNationalRegistrationIdentityCard/SingaporeNationalRegistrationIdentityCard.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` component documentation.
