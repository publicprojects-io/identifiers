# Spec: National Passport Number (Slovakia) — Ruby

- **Package**: `publicprojects-slovensko-pas`
- **Source**: [`lib/publicprojects/slovensko_pas.rb`](../lib/publicprojects/slovensko_pas.rb)
- **Status**: implemented
- **Twin**: the Rust crate `slovensko-pas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `slovensko-pas` components and validator; [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)

This file is the contract for the package and the source of truth. Where the code, the
YARD documentation comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Slovakia (Slovensko) |
| ISO 3166 code | `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published |

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

Where a person finds it: Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Normalization

### `PublicProjects::SlovenskoPas.compact(value) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `String`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `AB1234567` | `AB1234567` |

## Contract

### `PublicProjects::SlovenskoPas.validate(value) -> Symbol or nil`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two upper-case letters followed by seven digits. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `:characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `:length`: too few or too many characters once separators are removed.
3. `:structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::Checksum)` ↔ `:checksum`, and likewise for each kind).

- `valid?(x)` is true exactly when `validate(x)` is `nil`.
- `Identifier.parse(x)` (and `Identifier.new(x)`) raises `Error` with `#kind == k` exactly when `validate(x)` is `k`; otherwise it holds `compact(x)`.
- `Identifier.try_parse(x)` is `nil` exactly when `parse` would raise.
- `#value` and `#to_s` give the compact form; `==`, `eql?`, `hash` and `<=>` use it. Instances are frozen.
- A value that is not a `String` raises `TypeError` from every function. A `String` in any encoding, valid or not, never raises.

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
| `AB1234567` | `nil` |
| `AB123456` | `:length` |
| `0B1234567` | `:structure` |
| `§B1234567` | `:characters` |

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
2. the code in `lib/publicprojects/slovensko_pas.rb`, and the Rust twin's;
3. the YARD documentation comments and the README;
4. the tests, including the worked examples table above.

## References

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` component documentation.
