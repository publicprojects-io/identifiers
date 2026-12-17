# Spec: National Identity Card Number (Liechtenstein) — Elixir

- **Package**: `liechtenstein_national_identity_card_number`
- **Source**: [`lib/liechtenstein_national_identity_card_number.ex`](../lib/liechtenstein_national_identity_card_number.ex)
- **Status**: implemented
- **Twin**: the Rust crate `liechtenstein-national-identity-card-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `liechtenstein-national-identity-card-number` components and validator; [National identity card](https://en.wikipedia.org/wiki/National_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Liechtenstein |
| ISO 3166 code | `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published |

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

Where a person finds it: Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `ID022143586` | `ID022143586` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `:characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `:length`: too few or too many characters once separators are removed.
3. `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `:ok` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `:ok`, `Err(Error::K)` ↔ `{:error, :k}`).

- `validate/1` returns either `:ok` or `{:error, kind}`, where `kind` is one of `:characters`, `:length`, `:checksum`, `:date`, `:structure`.
- `valid?(x)` is true exactly when `validate(x)` is `:ok`.
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.LiechtensteinNationalIdentityCardNumber{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.LiechtensteinNationalIdentityCardNumber.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.LiechtensteinNationalIdentityCardNumber{}` gives the compact form; two structs are equal when their compact forms are equal.
- A non-binary argument raises `FunctionClauseError`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `:characters` | `characters that cannot appear in this identifier` | yes |
| `:length` | `the wrong number of characters` | yes |
| `:checksum` | `the check digit or check letter does not match` | no |
| `:date` | `an embedded date that is not a real calendar date` | no |
| `:structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `ID022143586` | `:ok` |
| `ID0221435860` | `{:error, :length}` |
| `0D022143586` | `{:error, :structure}` |
| `§D022143586` | `{:error, :characters}` |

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
2. the code in `lib/liechtenstein_national_identity_card_number.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` component documentation.
