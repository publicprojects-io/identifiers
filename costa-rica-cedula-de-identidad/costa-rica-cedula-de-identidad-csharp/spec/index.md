# Spec: Identity Card Number (Costa Rica) — C#

- **Package**: `PublicProjects.CostaRicaCedulaDeIdentidad`
- **Source**: [`src/PublicProjects.CostaRicaCedulaDeIdentidad/CostaRicaCedulaDeIdentidad.cs`](../src/PublicProjects.CostaRicaCedulaDeIdentidad/CostaRicaCedulaDeIdentidad.cs)
- **Status**: implemented
- **Twin**: the Rust crate `costa-rica-cedula-de-identidad`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `costa-rica-cedula-de-identidad` components and validator; [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Costa Rica |
| ISO 3166 code | `CR` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad (Cédula de Persona Física) |
| Check digit | none published |

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

Where a person finds it: Printed on the cédula issued by the Tribunal Supremo de Elecciones, and used for tax, banking and health services.

## Format

A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the leading zeroes padded. It has no check digit, so only the parts and their lengths can be checked.

## Normalization

### `CostaRicaCedulaDeIdentidad.Compact(string value) : string`

- The identifier as the validator reads it: separators removed (keeps nothing but digits; the written form P-TTTT-AAAA is checked part by part); nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1-0613-0584` | `106130584` |
| `1-613-584` | `106130584` |

## Contract

### `CostaRicaCedulaDeIdentidad.Validate(string value) : CostaRicaCedulaDeIdentidadError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each. Written with dashes, each part is checked; written as one number, nine digits (or ten with a leading zero) are required. There is no check digit.
- The rules are tried in this order and the first broken is returned:

1. `CostaRicaCedulaDeIdentidadError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CostaRicaCedulaDeIdentidadError.Length`: too few or too many characters once separators are removed.
3. `CostaRicaCedulaDeIdentidadError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `CostaRicaCedulaDeIdentidadError.K`).

- `CostaRicaCedulaDeIdentidad.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `CostaRicaCedulaDeIdentidad.Parse(x)` throws `CostaRicaCedulaDeIdentidadException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `CostaRicaCedulaDeIdentidad.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CostaRicaCedulaDeIdentidadError.Characters` | `characters that cannot appear in this identifier` | yes |
| `CostaRicaCedulaDeIdentidadError.Length` | `the wrong number of characters` | yes |
| `CostaRicaCedulaDeIdentidadError.Checksum` | `the check digit or check letter does not match` | no |
| `CostaRicaCedulaDeIdentidadError.Date` | `an embedded date that is not a real calendar date` | no |
| `CostaRicaCedulaDeIdentidadError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1-0613-0584` | `null` |
| `1-613-584` | `null` |
| `0106130584` | `null` |
| `0006130584` | `CostaRicaCedulaDeIdentidadError.Structure` |
| `10613058` | `CostaRicaCedulaDeIdentidadError.Length` |
| `§-0613-0584` | `CostaRicaCedulaDeIdentidadError.Characters` |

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
2. the code in `src/PublicProjects.CostaRicaCedulaDeIdentidad/CostaRicaCedulaDeIdentidad.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Cédula de identidad (Costa Rica)](https://es.wikipedia.org/wiki/C%C3%A9dula_de_identidad_(Costa_Rica))
- Lily Design System `costa-rica-cedula-de-identidad-input` and `costa-rica-cedula-de-identidad-view` component documentation.
