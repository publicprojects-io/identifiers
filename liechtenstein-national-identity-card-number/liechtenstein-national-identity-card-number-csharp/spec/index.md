# Spec: National Identity Card Number (Liechtenstein) — C#

- **Package**: `PublicProjects.LiechtensteinNationalIdentityCardNumber`
- **Source**: [`src/PublicProjects.LiechtensteinNationalIdentityCardNumber/LiechtensteinNationalIdentityCardNumber.cs`](../src/PublicProjects.LiechtensteinNationalIdentityCardNumber/LiechtensteinNationalIdentityCardNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `liechtenstein-national-identity-card-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `liechtenstein-national-identity-card-number` components and validator; [National identity card](https://en.wikipedia.org/wiki/National_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Liechtenstein |
| ISO 3166 code | `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published |

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

Where a person finds it: Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Normalization

### `LiechtensteinNationalIdentityCardNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `ID022143586` | `ID022143586` |

## Contract

### `LiechtensteinNationalIdentityCardNumber.Validate(string value) : LiechtensteinNationalIdentityCardNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `LiechtensteinNationalIdentityCardNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LiechtensteinNationalIdentityCardNumberError.Length`: too few or too many characters once separators are removed.
3. `LiechtensteinNationalIdentityCardNumberError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `LiechtensteinNationalIdentityCardNumberError.K`).

- `LiechtensteinNationalIdentityCardNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `LiechtensteinNationalIdentityCardNumber.Parse(x)` throws `LiechtensteinNationalIdentityCardNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `LiechtensteinNationalIdentityCardNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LiechtensteinNationalIdentityCardNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `LiechtensteinNationalIdentityCardNumberError.Length` | `the wrong number of characters` | yes |
| `LiechtensteinNationalIdentityCardNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `LiechtensteinNationalIdentityCardNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `LiechtensteinNationalIdentityCardNumberError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `ID022143586` | `null` |
| `ID0221435860` | `LiechtensteinNationalIdentityCardNumberError.Length` |
| `0D022143586` | `LiechtensteinNationalIdentityCardNumberError.Structure` |
| `§D022143586` | `LiechtensteinNationalIdentityCardNumberError.Characters` |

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
2. the code in `src/PublicProjects.LiechtensteinNationalIdentityCardNumber/LiechtensteinNationalIdentityCardNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` component documentation.
