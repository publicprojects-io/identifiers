# Spec: National Code (Iran) — C#

- **Package**: `PublicProjects.IranKodEMelli`
- **Source**: [`src/PublicProjects.IranKodEMelli/IranKodEMelli.cs`](../src/PublicProjects.IranKodEMelli/IranKodEMelli.cs)
- **Status**: implemented
- **Twin**: the Rust crate `iran-kod-e-melli`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `iran-kod-e-melli` components and validator; [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Iran (ایران (Īrān)) |
| ISO 3166 code | `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes |

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

Where a person finds it: Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Normalization

### `IranKodEMelli.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `0499370899` | `0499370899` |

## Contract

### `IranKodEMelli.Validate(string value) : IranKodEMelliError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).
- The rules are tried in this order and the first broken is returned:

1. `IranKodEMelliError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `IranKodEMelliError.Length`: too few or too many characters once separators are removed.
3. `IranKodEMelliError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `IranKodEMelliError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `IranKodEMelliError.K`).

- `IranKodEMelli.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `IranKodEMelli.Parse(x)` throws `IranKodEMelliException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `IranKodEMelli.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `IranKodEMelliError.Characters` | `characters that cannot appear in this identifier` | yes |
| `IranKodEMelliError.Length` | `the wrong number of characters` | yes |
| `IranKodEMelliError.Checksum` | `the check digit or check letter does not match` | yes |
| `IranKodEMelliError.Date` | `an embedded date that is not a real calendar date` | no |
| `IranKodEMelliError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `0499370899` | `null` |
| `0499370898` | `IranKodEMelliError.Checksum` |
| `1111111111` | `IranKodEMelliError.Structure` |
| `049937089` | `IranKodEMelliError.Length` |
| `049937089x` | `IranKodEMelliError.Characters` |
| `0499370090` | `null` |
| `0499370041` | `null` |
| `0499370890` | `IranKodEMelliError.Checksum` |
| `§499370899` | `IranKodEMelliError.Characters` |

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
2. the code in `src/PublicProjects.IranKodEMelli/IranKodEMelli.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` component documentation.
