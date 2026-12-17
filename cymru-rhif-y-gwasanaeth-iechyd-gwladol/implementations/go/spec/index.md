# Spec: National Health Service (NHS) Number (Wales) — Go

- **Package**: `github.com/publicprojects-io/cymru-rhif-y-gwasanaeth-iechyd-gwladol/implementations/go`
- **Source**: [`cymru_rhif_y_gwasanaeth_iechyd_gwladol.go`](../cymru_rhif_y_gwasanaeth_iechyd_gwladol.go)
- **Status**: implemented
- **Twin**: the Rust crate `cymru-rhif-y-gwasanaeth-iechyd-gwladol`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
Go doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `Compact(value string) string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never panics.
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

### `Validate(value string) error`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`).

- `Validate` returns either `nil` or an `ErrorKind` value.
- `IsValid(x)` is true exactly when `Validate(x)` is nil.
- `Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `CymruRhifYGwasanaethIechydGwladol` holding `Compact(x)`.
- `CymruRhifYGwasanaethIechydGwladol.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.
- The zero `CymruRhifYGwasanaethIechydGwladol` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | yes |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `nil` |
| `9434765919` | `nil` |
| `943 476 5900` | `nil` |
| `999 999 9999` | `nil` |
| `943 476 5918` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `943 476 5960` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `943 476 591` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Length` |
| `943 476 59190` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Length` |
| `943 476 591X` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters` |
| (empty string) | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters` |
| `9434765080` | `nil` |
| `9434765030` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `9434765918` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Checksum` |
| `§43 476 5919` | `cymru_rhif_y_gwasanaeth_iechyd_gwladol.Characters` |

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
2. the code in `cymru_rhif_y_gwasanaeth_iechyd_gwladol.go`, and the Rust twin's;
3. the Go doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `cymru-rhif-y-gwasanaeth-iechyd-gwladol-input` and `cymru-rhif-y-gwasanaeth-iechyd-gwladol-view` component documentation.
