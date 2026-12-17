# Spec: Community Health Index (CHI) Number (Scotland) — Elixir

- **Package**: `alba_community_health_index`
- **Source**: [`lib/alba_community_health_index.ex`](../lib/alba_community_health_index.ex)
- **Status**: implemented
- **Twin**: the Rust crate `alba-community-health-index`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `alba-community-health-index` components and validator; [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)

This file is the contract for the package and the source of truth. Where the code, the
`@doc` documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Scotland (Alba) |
| ISO 3166 code | `GB-SCT` |
| Identifier | Community Health Index (CHI) Number |
| Native name | Community Health Index (CHI) Number |
| Check digit | yes |

Ten-digit number identifying every patient registered with NHS Scotland; encodes the date of birth (DDMMYY), two random digits, a sex digit (odd male, even female), and a Modulus-11 check digit.

Where a person finds it: Printed on the NHS Scotland medical card, prescriptions, GP correspondence, hospital appointment letters, and the NHS Inform patient portal.

## Format

10 digits encoding date of birth (DDMMYY) + two random digits + a sex digit (odd male, even female) + a Modulus-11 check digit.

## Normalization

### `compact(value)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never raises for a binary.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `010180 1238` | `0101801238` |

## Contract

### `validate(value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: the date of birth as DDMMYY (the century is not encoded, so 29 February is always allowed), two digits, a sex digit, and a Modulus-11 check digit over the first nine with weights 10 down to 2, the same check as the NHS number; a check of 10 is never issued.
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
- `parse(x)` returns `{:error, kind}` exactly when `validate(x)` does; otherwise `{:ok, %PublicProjects.AlbaCommunityHealthIndex{value: compact(x)}}`.
- `parse!(x)` returns the struct, or raises `PublicProjects.AlbaCommunityHealthIndex.Error` with the same `kind`; its message is `describe(kind)`.
- `to_string/1` of a `%PublicProjects.AlbaCommunityHealthIndex{}` gives the compact form; two structs are equal when their compact forms are equal.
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
| `010180 1238` | `:ok` |
| `0101801239` | `{:error, :checksum}` |
| `3201801238` | `{:error, :date}` |
| `010101001` | `{:error, :length}` |
| `§10180 1238` | `{:error, :characters}` |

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
2. the code in `lib/alba_community_health_index.ex`, and the Rust twin's;
3. the `@doc` documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National Health Service Central Register](https://en.wikipedia.org/wiki/National_Health_Service_Central_Register)
- Lily Design System `alba-community-health-index-input` and `alba-community-health-index-view` component documentation.
