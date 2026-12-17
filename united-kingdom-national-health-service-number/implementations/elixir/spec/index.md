# Spec: National Health Service (NHS) Number (United Kingdom) — Elixir

- **Package**: `united_kingdom_national_health_service_number`
- **Source**: [`lib/united_kingdom_national_health_service_number.ex`](../lib/united_kingdom_national_health_service_number.ex)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-health-service-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-health-service-number` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United Kingdom |
| ISO 3166 code | `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes |

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

Where a person finds it: NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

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

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `:characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `:length`: too few or too many characters once separators are removed.
3. `:checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `:ok` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `:ok`, `Err(Error::K)` ↔ `{:error, :k}`).

- `validate/1` returns either `:ok` or `{:error, kind}`, where `kind` is one of `:characters`, `:length`, `:checksum`, `:date`, `:structure`.
- `valid?(x)` is true exactly when `validate(x)` is `:ok`.
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.UnitedKingdomNationalHealthServiceNumber{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.UnitedKingdomNationalHealthServiceNumber.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.UnitedKingdomNationalHealthServiceNumber{}` gives the compact form; two structs are equal when their compact forms are equal.
- A non-binary argument raises `FunctionClauseError`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `:characters` | `characters that cannot appear in this identifier` | yes |
| `:length` | `the wrong number of characters` | yes |
| `:checksum` | `the check digit or check letter does not match` | yes |
| `:date` | `an embedded date that is not a real calendar date` | no |
| `:structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `:ok` |
| `9434765919` | `:ok` |
| `943 476 5900` | `:ok` |
| `999 999 9999` | `:ok` |
| `943 476 5918` | `{:error, :checksum}` |
| `943 476 5960` | `{:error, :checksum}` |
| `943 476 591` | `{:error, :length}` |
| `943 476 59190` | `{:error, :length}` |
| `943 476 591X` | `{:error, :characters}` |
| (empty string) | `{:error, :characters}` |
| `9434765080` | `:ok` |
| `9434765030` | `{:error, :checksum}` |
| `9434765918` | `{:error, :checksum}` |
| `§43 476 5919` | `{:error, :characters}` |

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
2. the code in `lib/united_kingdom_national_health_service_number.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` component documentation.
