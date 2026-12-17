# Spec: French Social Security Number (NIR) (France) — C#

- **Package**: `PublicProjects.FranceNumeroDIdentificationAuRepertoire`
- **Source**: [`src/PublicProjects.FranceNumeroDIdentificationAuRepertoire/FranceNumeroDIdentificationAuRepertoire.cs`](../src/PublicProjects.FranceNumeroDIdentificationAuRepertoire/FranceNumeroDIdentificationAuRepertoire.cs)
- **Status**: implemented
- **Twin**: the Rust crate `france-numero-d-identification-au-repertoire`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `france-numero-d-identification-au-repertoire` components and validator; [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | France |
| ISO 3166 code | `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes |

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

Where a person finds it: Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Normalization

### `FranceNumeroDIdentificationAuRepertoire.Compact(string value) : string`

- The identifier as the validator reads it: separators removed (also upper-cases nothing; Corsica's 2A and 2B must be upper case); nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `2 55 08 14 168 025 38` | `255081416802538` |

## Contract

### `FranceNumeroDIdentificationAuRepertoire.Validate(string value) : FranceNumeroDIdentificationAuRepertoireError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.
- The rules are tried in this order and the first broken is returned:

1. `FranceNumeroDIdentificationAuRepertoireError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `FranceNumeroDIdentificationAuRepertoireError.Length`: too few or too many characters once separators are removed.
3. `FranceNumeroDIdentificationAuRepertoireError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `FranceNumeroDIdentificationAuRepertoireError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `FranceNumeroDIdentificationAuRepertoireError.K`).

- `FranceNumeroDIdentificationAuRepertoire.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `FranceNumeroDIdentificationAuRepertoire.Parse(x)` throws `FranceNumeroDIdentificationAuRepertoireException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `FranceNumeroDIdentificationAuRepertoire.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `FranceNumeroDIdentificationAuRepertoireError.Characters` | `characters that cannot appear in this identifier` | yes |
| `FranceNumeroDIdentificationAuRepertoireError.Length` | `the wrong number of characters` | yes |
| `FranceNumeroDIdentificationAuRepertoireError.Checksum` | `the check digit or check letter does not match` | yes |
| `FranceNumeroDIdentificationAuRepertoireError.Date` | `an embedded date that is not a real calendar date` | no |
| `FranceNumeroDIdentificationAuRepertoireError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `null` |
| `185072C12345600` | `FranceNumeroDIdentificationAuRepertoireError.Characters` |
| `1850775123456` | `FranceNumeroDIdentificationAuRepertoireError.Length` |
| `1850775123456x1` | `FranceNumeroDIdentificationAuRepertoireError.Characters` |
| `A55081416802538` | `FranceNumeroDIdentificationAuRepertoireError.Structure` |
| `055081416802538` | `FranceNumeroDIdentificationAuRepertoireError.Checksum` |
| `§ 55 08 14 168 025 38` | `FranceNumeroDIdentificationAuRepertoireError.Characters` |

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
2. the code in `src/PublicProjects.FranceNumeroDIdentificationAuRepertoire/FranceNumeroDIdentificationAuRepertoire.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` component documentation.
