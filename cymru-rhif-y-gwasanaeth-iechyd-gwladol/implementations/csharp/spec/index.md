# Spec: National Health Service (NHS) Number (Wales) — C#

- **Package**: `PublicProjects.CymruRhifYGwasanaethIechydGwladol`
- **Source**: [`src/PublicProjects.CymruRhifYGwasanaethIechydGwladol/CymruRhifYGwasanaethIechydGwladol.cs`](../src/PublicProjects.CymruRhifYGwasanaethIechydGwladol/CymruRhifYGwasanaethIechydGwladol.cs)
- **Status**: implemented
- **Twin**: the Rust crate `cymru-rhif-y-gwasanaeth-iechyd-gwladol`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Wales (Cymru) |
| ISO 3166 code | `GB-CYM` |
| Identifier | National Health Service (NHS) Number |
| Native name | Rhif y Gwasanaeth Iechyd Gwladol (Rhif GIG) |
| Check digit | yes |

Ten-digit identifier in 3-3-4 format with a Modulus-11 check digit, shared with England and the Isle of Man and issued at birth or on first registration with a GP.

Where a person finds it: NHS Wales medical card, GP correspondence, prescriptions, hospital appointment letters, and the NHS Wales App.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit (shared with England and the Isle of Man).

## Normalization

### `CymruRhifYGwasanaethIechydGwladol.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `943 476 5919` | `9434765919` |
| `943 476 5900` | `9434765900` |
| `999 999 9999` | `9999999999` |
| `943 476 5918` | `9434765918` |
| `943 476 5960` | `9434765960` |
| `943 476 591` | `943476591` |
| `943 476 59190` | `94347659190` |
| `943 476 591X` | `943476591X` |

## Contract

### `CymruRhifYGwasanaethIechydGwladol.Validate(string value) : CymruRhifYGwasanaethIechydGwladolError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `CymruRhifYGwasanaethIechydGwladolError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CymruRhifYGwasanaethIechydGwladolError.Length`: too few or too many characters once separators are removed.
3. `CymruRhifYGwasanaethIechydGwladolError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `CymruRhifYGwasanaethIechydGwladolError.K`).

- `CymruRhifYGwasanaethIechydGwladol.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `CymruRhifYGwasanaethIechydGwladol.Parse(x)` throws `CymruRhifYGwasanaethIechydGwladolException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `CymruRhifYGwasanaethIechydGwladol.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CymruRhifYGwasanaethIechydGwladolError.Characters` | `characters that cannot appear in this identifier` | yes |
| `CymruRhifYGwasanaethIechydGwladolError.Length` | `the wrong number of characters` | yes |
| `CymruRhifYGwasanaethIechydGwladolError.Checksum` | `the check digit or check letter does not match` | yes |
| `CymruRhifYGwasanaethIechydGwladolError.Date` | `an embedded date that is not a real calendar date` | no |
| `CymruRhifYGwasanaethIechydGwladolError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `CymruRhifYGwasanaethIechydGwladolError.Checksum` |
| `943 476 5960` | `CymruRhifYGwasanaethIechydGwladolError.Checksum` |
| `943 476 591` | `CymruRhifYGwasanaethIechydGwladolError.Length` |
| `943 476 59190` | `CymruRhifYGwasanaethIechydGwladolError.Length` |
| `943 476 591X` | `CymruRhifYGwasanaethIechydGwladolError.Characters` |
| (empty string) | `CymruRhifYGwasanaethIechydGwladolError.Characters` |
| `9434765080` | `null` |
| `9434765030` | `CymruRhifYGwasanaethIechydGwladolError.Checksum` |
| `9434765918` | `CymruRhifYGwasanaethIechydGwladolError.Checksum` |
| `§43 476 5919` | `CymruRhifYGwasanaethIechydGwladolError.Characters` |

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
2. the code in `src/PublicProjects.CymruRhifYGwasanaethIechydGwladol/CymruRhifYGwasanaethIechydGwladol.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol-input` and `cymru-rhif-y-gwasanaeth-iechyd-gwladol-view` component documentation.
