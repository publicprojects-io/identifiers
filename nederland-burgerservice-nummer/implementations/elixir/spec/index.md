# Spec: Citizen Service Number (BSN) (Netherlands) — Elixir

- **Package**: `nederland_burgerservice_nummer`
- **Source**: [`lib/nederland_burgerservice_nummer.ex`](../lib/nederland_burgerservice_nummer.ex)
- **Status**: implemented
- **Twin**: the Rust crate `nederland-burgerservice-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nederland-burgerservice-nummer` components and validator; [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Netherlands (Nederland) |
| ISO 3166 code | `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes |

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

Where a person finds it: Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `111222333` | `111222333` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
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
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.NederlandBurgerserviceNummer{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.NederlandBurgerserviceNummer.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.NederlandBurgerserviceNummer{}` gives the compact form; two structs are equal when their compact forms are equal.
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
| `111222333` | `:ok` |
| `111222334` | `{:error, :checksum}` |
| `000000000` | `{:error, :checksum}` |
| `11122233` | `{:error, :length}` |
| `11122233a` | `{:error, :characters}` |
| `§11222333` | `{:error, :characters}` |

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
2. the code in `lib/nederland_burgerservice_nummer.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` component documentation.
