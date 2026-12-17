# Spec: Citizenship Card Number (Colombia) — C#

- **Package**: `PublicProjects.ColombiaCedulaDeCiudadania`
- **Source**: [`src/PublicProjects.ColombiaCedulaDeCiudadania/ColombiaCedulaDeCiudadania.cs`](../src/PublicProjects.ColombiaCedulaDeCiudadania/ColombiaCedulaDeCiudadania.cs)
- **Status**: implemented
- **Twin**: the Rust crate `colombia-cedula-de-ciudadania`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `colombia-cedula-de-ciudadania` components and validator; [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Colombia |
| ISO 3166 code | `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published |

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

Where a person finds it: Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Normalization

### `ColombiaCedulaDeCiudadania.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1.020.304.050` | `1020304050` |

## Contract

### `ColombiaCedulaDeCiudadania.Validate(string value) : ColombiaCedulaDeCiudadaniaError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Six to ten digits, usually written with dots as thousands separators. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `ColombiaCedulaDeCiudadaniaError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ColombiaCedulaDeCiudadaniaError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ColombiaCedulaDeCiudadaniaError.K`).

- `ColombiaCedulaDeCiudadania.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `ColombiaCedulaDeCiudadania.Parse(x)` throws `ColombiaCedulaDeCiudadaniaException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `ColombiaCedulaDeCiudadania.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ColombiaCedulaDeCiudadaniaError.Characters` | `characters that cannot appear in this identifier` | yes |
| `ColombiaCedulaDeCiudadaniaError.Length` | `the wrong number of characters` | yes |
| `ColombiaCedulaDeCiudadaniaError.Checksum` | `the check digit or check letter does not match` | no |
| `ColombiaCedulaDeCiudadaniaError.Date` | `an embedded date that is not a real calendar date` | no |
| `ColombiaCedulaDeCiudadaniaError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1.020.304.050` | `null` |
| `10203040500` | `ColombiaCedulaDeCiudadaniaError.Length` |
| `§.020.304.050` | `ColombiaCedulaDeCiudadaniaError.Characters` |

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
2. the code in `src/PublicProjects.ColombiaCedulaDeCiudadania/ColombiaCedulaDeCiudadania.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` component documentation.
