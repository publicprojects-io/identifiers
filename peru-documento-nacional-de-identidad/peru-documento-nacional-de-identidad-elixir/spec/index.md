# Spec: National Identity Document (DNI) (Peru) — Elixir

- **Package**: `peru_documento_nacional_de_identidad`
- **Source**: [`lib/peru_documento_nacional_de_identidad.ex`](../lib/peru_documento_nacional_de_identidad.ex)
- **Status**: implemented
- **Twin**: the Rust crate `peru-documento-nacional-de-identidad`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `peru-documento-nacional-de-identidad` components and validator; [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Peru (Perú) |
| ISO 3166 code | `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes |

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

Where a person finds it: Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `10117410-2` | `101174102` |
| `10117410-G` | `10117410G` |
| `10117410-3` | `101174103` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.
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
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.PeruDocumentoNacionalDeIdentidad{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.PeruDocumentoNacionalDeIdentidad.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.PeruDocumentoNacionalDeIdentidad{}` gives the compact form; two structs are equal when their compact forms are equal.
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
| `10117410-2` | `:ok` |
| `10117410` | `:ok` |
| `10117410-G` | `:ok` |
| `10117410-3` | `{:error, :checksum}` |
| `1011741020` | `{:error, :length}` |
| `§0117410-2` | `{:error, :characters}` |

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
2. the code in `lib/peru_documento_nacional_de_identidad.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` component documentation.
