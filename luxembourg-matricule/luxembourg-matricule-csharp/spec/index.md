# Spec: National Identification Number (Matricule) (Luxembourg) — C#

- **Package**: `PublicProjects.LuxembourgMatricule`
- **Source**: [`src/PublicProjects.LuxembourgMatricule/LuxembourgMatricule.cs`](../src/PublicProjects.LuxembourgMatricule/LuxembourgMatricule.cs)
- **Status**: implemented
- **Twin**: the Rust crate `luxembourg-matricule`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `luxembourg-matricule` components and validator; [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Luxembourg |
| ISO 3166 code | `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes |

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

Where a person finds it: Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Normalization

### `LuxembourgMatricule.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1893 1201 05732` | `1893120105732` |

## Contract

### `LuxembourgMatricule.Validate(string value) : LuxembourgMatriculeError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.
- The rules are tried in this order and the first broken is returned:

1. `LuxembourgMatriculeError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LuxembourgMatriculeError.Length`: too few or too many characters once separators are removed.
3. `LuxembourgMatriculeError.Date`: the embedded date of birth is not a real calendar date.
4. `LuxembourgMatriculeError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `LuxembourgMatriculeError.K`).

- `LuxembourgMatricule.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `LuxembourgMatricule.Parse(x)` throws `LuxembourgMatriculeException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `LuxembourgMatricule.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LuxembourgMatriculeError.Characters` | `characters that cannot appear in this identifier` | yes |
| `LuxembourgMatriculeError.Length` | `the wrong number of characters` | yes |
| `LuxembourgMatriculeError.Checksum` | `the check digit or check letter does not match` | yes |
| `LuxembourgMatriculeError.Date` | `an embedded date that is not a real calendar date` | yes |
| `LuxembourgMatriculeError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1893 1201 05732` | `null` |
| `1893120105742` | `LuxembourgMatriculeError.Checksum` |
| `1893120105733` | `LuxembourgMatriculeError.Checksum` |
| `1893130105732` | `LuxembourgMatriculeError.Date` |
| `189312010573` | `LuxembourgMatriculeError.Length` |
| `§893 1201 05732` | `LuxembourgMatriculeError.Characters` |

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
2. the code in `src/PublicProjects.LuxembourgMatricule/LuxembourgMatricule.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` component documentation.
