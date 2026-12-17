# Spec: ECOWAS Biometric Identity Card Number (Senegal) — C#

- **Package**: `PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao`
- **Source**: [`src/PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao/SenegalCarteDIdentiteBiometriqueCedeao.cs`](../src/PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao/SenegalCarteDIdentiteBiometriqueCedeao.cs)
- **Status**: implemented
- **Twin**: the Rust crate `senegal-carte-d-identite-biometrique-cedeao`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `senegal-carte-d-identite-biometrique-cedeao` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Senegal (Sénégal) |
| ISO 3166 code | `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published |

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

Where a person finds it: Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Normalization

### `SenegalCarteDIdentiteBiometriqueCedeao.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1 01 19800115 12345 6` | `10119800115123456` |

## Contract

### `SenegalCarteDIdentiteBiometriqueCedeao.Validate(string value) : SenegalCarteDIdentiteBiometriqueCedeaoError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `SenegalCarteDIdentiteBiometriqueCedeaoError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SenegalCarteDIdentiteBiometriqueCedeaoError.Length`: too few or too many characters once separators are removed.
3. `SenegalCarteDIdentiteBiometriqueCedeaoError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SenegalCarteDIdentiteBiometriqueCedeaoError.Date`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `SenegalCarteDIdentiteBiometriqueCedeaoError.K`).

- `SenegalCarteDIdentiteBiometriqueCedeao.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `SenegalCarteDIdentiteBiometriqueCedeao.Parse(x)` throws `SenegalCarteDIdentiteBiometriqueCedeaoException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `SenegalCarteDIdentiteBiometriqueCedeao.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Characters` | `characters that cannot appear in this identifier` | yes |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Length` | `the wrong number of characters` | yes |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Checksum` | `the check digit or check letter does not match` | no |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Date` | `an embedded date that is not a real calendar date` | yes |
| `SenegalCarteDIdentiteBiometriqueCedeaoError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `null` |
| `1011980011512345` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Length` |
| `30119800115123456` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Structure` |
| `10119800230123456` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Date` |
| `21420000229000011` | `null` |
| `§ 01 19800115 12345 6` | `SenegalCarteDIdentiteBiometriqueCedeaoError.Characters` |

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
2. the code in `src/PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao/SenegalCarteDIdentiteBiometriqueCedeao.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` component documentation.
