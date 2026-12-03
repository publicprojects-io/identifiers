# Spec: Computerized National Identity Card Number (CNIC) (Pakistan) — C#

- **Package**: `PublicProjects.PakistanComputerizedNationalIdentityCard`
- **Source**: [`src/PublicProjects.PakistanComputerizedNationalIdentityCard/PakistanComputerizedNationalIdentityCard.cs`](../src/PublicProjects.PakistanComputerizedNationalIdentityCard/PakistanComputerizedNationalIdentityCard.cs)
- **Status**: implemented
- **Twin**: the Rust crate `pakistan-computerized-national-identity-card`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `pakistan-computerized-national-identity-card` components and validator; [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)) |
| ISO 3166 code | `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published |

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

Where a person finds it: Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Normalization

### `PakistanComputerizedNationalIdentityCard.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `35202-1234567-1` | `3520212345671` |

## Contract

### `PakistanComputerizedNationalIdentityCard.Validate(string value) : PakistanComputerizedNationalIdentityCardError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `PakistanComputerizedNationalIdentityCardError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PakistanComputerizedNationalIdentityCardError.Length`: too few or too many characters once separators are removed.
3. `PakistanComputerizedNationalIdentityCardError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `PakistanComputerizedNationalIdentityCardError.K`).

- `PakistanComputerizedNationalIdentityCard.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `PakistanComputerizedNationalIdentityCard.Parse(x)` throws `PakistanComputerizedNationalIdentityCardException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `PakistanComputerizedNationalIdentityCard.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PakistanComputerizedNationalIdentityCardError.Characters` | `characters that cannot appear in this identifier` | yes |
| `PakistanComputerizedNationalIdentityCardError.Length` | `the wrong number of characters` | yes |
| `PakistanComputerizedNationalIdentityCardError.Checksum` | `the check digit or check letter does not match` | no |
| `PakistanComputerizedNationalIdentityCardError.Date` | `an embedded date that is not a real calendar date` | no |
| `PakistanComputerizedNationalIdentityCardError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `35202-1234567-1` | `null` |
| `352021234567` | `PakistanComputerizedNationalIdentityCardError.Length` |
| `0520212345671` | `PakistanComputerizedNationalIdentityCardError.Structure` |
| `§5202-1234567-1` | `PakistanComputerizedNationalIdentityCardError.Characters` |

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
2. the code in `src/PublicProjects.PakistanComputerizedNationalIdentityCard/PakistanComputerizedNationalIdentityCard.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` component documentation.
