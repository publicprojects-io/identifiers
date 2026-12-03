# Spec: Tax Identification Number (NIP) (Poland) — Elixir

- **Package**: `polska_numer_identyfikacji_podatkowej`
- **Source**: [`lib/polska_numer_identyfikacji_podatkowej.ex`](../lib/polska_numer_identyfikacji_podatkowej.ex)
- **Status**: implemented
- **Twin**: the Rust crate `polska-numer-identyfikacji-podatkowej`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `polska-numer-identyfikacji-podatkowej` components and validator; [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Poland (Polska) |
| ISO 3166 code | `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes |

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

Where a person finds it: NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

## Format

10 numeric digits used for tax identification.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `123-456-32-18` | `1234563218` |
| `526-025-02-74` | `5260250274` |
| `526-025-02` | `52602502` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).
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
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.PolskaNumerIdentyfikacjiPodatkowej{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.PolskaNumerIdentyfikacjiPodatkowej.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.PolskaNumerIdentyfikacjiPodatkowej{}` gives the compact form; two structs are equal when their compact forms are equal.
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
| `123-456-32-18` | `:ok` |
| `526-025-02-74` | `:ok` |
| `526-025-02` | `{:error, :length}` |
| `0234563218` | `{:error, :checksum}` |
| `§23-456-32-18` | `{:error, :characters}` |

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
2. the code in `lib/polska_numer_identyfikacji_podatkowej.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` component documentation.
