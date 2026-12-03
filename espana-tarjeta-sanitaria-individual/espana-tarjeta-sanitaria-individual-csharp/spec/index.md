# Spec: Individual Health Card (TSI) (Spain) — C#

- **Package**: `PublicProjects.EspanaTarjetaSanitariaIndividual`
- **Source**: [`src/PublicProjects.EspanaTarjetaSanitariaIndividual/EspanaTarjetaSanitariaIndividual.cs`](../src/PublicProjects.EspanaTarjetaSanitariaIndividual/EspanaTarjetaSanitariaIndividual.cs)
- **Status**: implemented
- **Twin**: the Rust crate `espana-tarjeta-sanitaria-individual`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `espana-tarjeta-sanitaria-individual` components and validator; [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Spain (España) |
| ISO 3166 code | `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
| Check digit | none published |

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

Where a person finds it: Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

## Format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Normalization

### `EspanaTarjetaSanitariaIndividual.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `BBBB12345678` | `BBBB12345678` |

## Contract

### `EspanaTarjetaSanitariaIndividual.Validate(string value) : EspanaTarjetaSanitariaIndividualError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.
- The rules are tried in this order and the first broken is returned:

1. `EspanaTarjetaSanitariaIndividualError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `EspanaTarjetaSanitariaIndividualError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `EspanaTarjetaSanitariaIndividualError.K`).

- `EspanaTarjetaSanitariaIndividual.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `EspanaTarjetaSanitariaIndividual.Parse(x)` throws `EspanaTarjetaSanitariaIndividualException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `EspanaTarjetaSanitariaIndividual.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `EspanaTarjetaSanitariaIndividualError.Characters` | `characters that cannot appear in this identifier` | yes |
| `EspanaTarjetaSanitariaIndividualError.Length` | `the wrong number of characters` | yes |
| `EspanaTarjetaSanitariaIndividualError.Checksum` | `the check digit or check letter does not match` | no |
| `EspanaTarjetaSanitariaIndividualError.Date` | `an embedded date that is not a real calendar date` | no |
| `EspanaTarjetaSanitariaIndividualError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `BBBB12345678` | `null` |
| `00000000000000000000` | `EspanaTarjetaSanitariaIndividualError.Length` |
| `§BBB12345678` | `EspanaTarjetaSanitariaIndividualError.Characters` |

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
2. the code in `src/PublicProjects.EspanaTarjetaSanitariaIndividual/EspanaTarjetaSanitariaIndividual.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)
- Lily Design System `espana-tarjeta-sanitaria-individual-input` and `espana-tarjeta-sanitaria-individual-view` component documentation.
