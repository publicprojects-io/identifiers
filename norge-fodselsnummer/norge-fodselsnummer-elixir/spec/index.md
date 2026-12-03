# Spec: Birth Number / 11-digit Personal ID (Norway) — Elixir

- **Package**: `norge_fodselsnummer`
- **Source**: [`lib/norge_fodselsnummer.ex`](../lib/norge_fodselsnummer.ex)
- **Status**: implemented
- **Twin**: the Rust crate `norge-fodselsnummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `norge-fodselsnummer` components and validator; [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Norway (Norge) |
| ISO 3166 code | `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes |

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

Where a person finds it: Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `01010750160` | `01010750160` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.
- The rules are tried in this order and the first broken is returned:

1. `:characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `:length`: too few or too many characters once separators are removed.
3. `:date`: the embedded date of birth is not a real calendar date.
4. `:checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `:ok` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `:ok`, `Err(Error::K)` ↔ `{:error, :k}`).

- `validate/1` returns either `:ok` or `{:error, kind}`, where `kind` is one of `:characters`, `:length`, `:checksum`, `:date`, `:structure`.
- `valid?(x)` is true exactly when `validate(x)` is `:ok`.
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.NorgeFodselsnummer{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.NorgeFodselsnummer.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.NorgeFodselsnummer{}` gives the compact form; two structs are equal when their compact forms are equal.
- A non-binary argument raises `FunctionClauseError`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `:characters` | `characters that cannot appear in this identifier` | yes |
| `:length` | `the wrong number of characters` | yes |
| `:checksum` | `the check digit or check letter does not match` | yes |
| `:date` | `an embedded date that is not a real calendar date` | yes |
| `:structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `01010750160` | `:ok` |
| `0101851000` | `{:error, :length}` |
| `0101851000x` | `{:error, :characters}` |
| `81010750160` | `{:error, :date}` |
| `11010750160` | `{:error, :checksum}` |
| `§1010750160` | `{:error, :characters}` |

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
2. the code in `lib/norge_fodselsnummer.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` component documentation.
