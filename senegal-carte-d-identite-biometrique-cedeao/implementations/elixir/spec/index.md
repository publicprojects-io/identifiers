# Spec: ECOWAS Biometric Identity Card Number (Senegal) — Elixir

- **Package**: `senegal_carte_d_identite_biometrique_cedeao`
- **Source**: [`lib/senegal_carte_d_identite_biometrique_cedeao.ex`](../lib/senegal_carte_d_identite_biometrique_cedeao.ex)
- **Status**: implemented
- **Twin**: the Rust crate `senegal-carte-d-identite-biometrique-cedeao`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `senegal-carte-d-identite-biometrique-cedeao` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Senegal (Sénégal) |
| ISO 3166 code | `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published |

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

Where a person finds it: Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `1 01 19800115 12345 6` | `10119800115123456` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `:characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `:length`: too few or too many characters once separators are removed.
3. `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `:date`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `:ok` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `:ok`, `Err(Error::K)` ↔ `{:error, :k}`).

- `validate/1` returns either `:ok` or `{:error, kind}`, where `kind` is one of `:characters`, `:length`, `:checksum`, `:date`, `:structure`.
- `valid?(x)` is true exactly when `validate(x)` is `:ok`.
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.SenegalCarteDIdentiteBiometriqueCedeao{}` gives the compact form; two structs are equal when their compact forms are equal.
- A non-binary argument raises `FunctionClauseError`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `:characters` | `characters that cannot appear in this identifier` | yes |
| `:length` | `the wrong number of characters` | yes |
| `:checksum` | `the check digit or check letter does not match` | no |
| `:date` | `an embedded date that is not a real calendar date` | yes |
| `:structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `:ok` |
| `1011980011512345` | `{:error, :length}` |
| `30119800115123456` | `{:error, :structure}` |
| `10119800230123456` | `{:error, :date}` |
| `21420000229000011` | `:ok` |
| `§ 01 19800115 12345 6` | `{:error, :characters}` |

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
2. the code in `lib/senegal_carte_d_identite_biometrique_cedeao.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` component documentation.
