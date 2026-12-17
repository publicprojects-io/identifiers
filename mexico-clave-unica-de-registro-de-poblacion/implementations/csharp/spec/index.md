# Spec: Unique Population Registry Code (CURP) (Mexico) — C#

- **Package**: `PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion`
- **Source**: [`src/PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion/MexicoClaveUnicaDeRegistroDePoblacion.cs`](../src/PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion/MexicoClaveUnicaDeRegistroDePoblacion.cs)
- **Status**: implemented
- **Twin**: the Rust crate `mexico-clave-unica-de-registro-de-poblacion`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `mexico-clave-unica-de-registro-de-poblacion` components and validator; [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Mexico (México) |
| ISO 3166 code | `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes |

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

Where a person finds it: Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Normalization

### `MexicoClaveUnicaDeRegistroDePoblacion.Compact(string value) : string`

- The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `GODE561231HDFRRN00` | `GODE561231HDFRRN00` |

## Contract

### `MexicoClaveUnicaDeRegistroDePoblacion.Validate(string value) : MexicoClaveUnicaDeRegistroDePoblacionError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `MexicoClaveUnicaDeRegistroDePoblacionError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `MexicoClaveUnicaDeRegistroDePoblacionError.Length`: too few or too many characters once separators are removed.
3. `MexicoClaveUnicaDeRegistroDePoblacionError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `MexicoClaveUnicaDeRegistroDePoblacionError.Date`: the embedded date of birth is not a real calendar date.
5. `MexicoClaveUnicaDeRegistroDePoblacionError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `MexicoClaveUnicaDeRegistroDePoblacionError.K`).

- `MexicoClaveUnicaDeRegistroDePoblacion.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `MexicoClaveUnicaDeRegistroDePoblacion.Parse(x)` throws `MexicoClaveUnicaDeRegistroDePoblacionException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `MexicoClaveUnicaDeRegistroDePoblacion.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `MexicoClaveUnicaDeRegistroDePoblacionError.Characters` | `characters that cannot appear in this identifier` | yes |
| `MexicoClaveUnicaDeRegistroDePoblacionError.Length` | `the wrong number of characters` | yes |
| `MexicoClaveUnicaDeRegistroDePoblacionError.Checksum` | `the check digit or check letter does not match` | yes |
| `MexicoClaveUnicaDeRegistroDePoblacionError.Date` | `an embedded date that is not a real calendar date` | yes |
| `MexicoClaveUnicaDeRegistroDePoblacionError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `null` |
| `HEGG560427MVZRRL04` | `null` |
| `GODE561231HDFRRN0` | `MexicoClaveUnicaDeRegistroDePoblacionError.Length` |
| `0ODE561231HDFRRN00` | `MexicoClaveUnicaDeRegistroDePoblacionError.Structure` |
| `GODE560231HDFRRN00` | `MexicoClaveUnicaDeRegistroDePoblacionError.Date` |
| `AODE561231HDFRRN00` | `MexicoClaveUnicaDeRegistroDePoblacionError.Checksum` |
| `GODE560229XDFRRN04` | `null` |
| `GODE561231ÑDFRRN00` | `MexicoClaveUnicaDeRegistroDePoblacionError.Structure` |
| `GODE561231ZDFRRN00` | `MexicoClaveUnicaDeRegistroDePoblacionError.Structure` |
| `§ODE561231HDFRRN00` | `MexicoClaveUnicaDeRegistroDePoblacionError.Characters` |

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
2. the code in `src/PublicProjects.MexicoClaveUnicaDeRegistroDePoblacion/MexicoClaveUnicaDeRegistroDePoblacion.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` component documentation.
