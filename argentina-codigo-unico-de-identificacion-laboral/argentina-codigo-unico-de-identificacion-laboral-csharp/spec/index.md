# Spec: Unique Labour Identification Code (CUIL) (Argentina) — C#

- **Package**: `PublicProjects.ArgentinaCodigoUnicoDeIdentificacionLaboral`
- **Source**: [`src/PublicProjects.ArgentinaCodigoUnicoDeIdentificacionLaboral/ArgentinaCodigoUnicoDeIdentificacionLaboral.cs`](../src/PublicProjects.ArgentinaCodigoUnicoDeIdentificacionLaboral/ArgentinaCodigoUnicoDeIdentificacionLaboral.cs)
- **Status**: implemented
- **Twin**: the Rust crate `argentina-codigo-unico-de-identificacion-laboral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `argentina-codigo-unico-de-identificacion-laboral` components and validator; [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Argentina |
| ISO 3166 code | `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes |

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

Where a person finds it: Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Normalization

### `ArgentinaCodigoUnicoDeIdentificacionLaboral.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `20-12345678-6` | `20123456786` |

## Contract

### `ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate(string value) : ArgentinaCodigoUnicoDeIdentificacionLaboralError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length`: too few or too many characters once separators are removed.
3. `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ArgentinaCodigoUnicoDeIdentificacionLaboralError.K`).

- `ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `ArgentinaCodigoUnicoDeIdentificacionLaboral.Parse(x)` throws `ArgentinaCodigoUnicoDeIdentificacionLaboralException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `ArgentinaCodigoUnicoDeIdentificacionLaboral.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters` | `characters that cannot appear in this identifier` | yes |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length` | `the wrong number of characters` | yes |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum` | `the check digit or check letter does not match` | yes |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Date` | `an embedded date that is not a real calendar date` | no |
| `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `20-12345678-6` | `null` |
| `2012345678` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length` |
| `00123456786` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure` |
| `30123456786` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum` |
| `§0-12345678-6` | `ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters` |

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
2. the code in `src/PublicProjects.ArgentinaCodigoUnicoDeIdentificacionLaboral/ArgentinaCodigoUnicoDeIdentificacionLaboral.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` component documentation.
