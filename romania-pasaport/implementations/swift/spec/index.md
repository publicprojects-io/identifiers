# Spec: National Passport Number (Romania) — Swift

- **Package**: `romania-pasaport-with-swift`
- **Source**: [`Sources/PublicProjectsRomaniaPasaport/RomaniaPasaport.swift`](../Sources/PublicProjectsRomaniaPasaport/RomaniaPasaport.swift)
- **Status**: implemented
- **Twin**: the Rust crate `romania-pasaport`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `romania-pasaport` components and validator; [Romanian passport](https://en.wikipedia.org/wiki/Romanian_passport)

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Romania (România) |
| ISO 3166 code | `RO` |
| Identifier | National Passport Number |
| Native name | Paşaport |
| Check digit | none published |

Eight characters: positions 1 and 2 are letters [A-Z] and positions 3–8 are digits [0-9].

Where a person finds it: Romanian passport (Paşaport), printed on the data page.

## Format

8 characters: positions 1-2 [A-Z] and positions 3-8 [0-9].

## Normalization

### `RomaniaPasaport.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `AB123456` | `AB123456` |

## Contract

### `RomaniaPasaport.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two upper-case letters followed by six digits. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.
3. `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `RomaniaPasaport` holding `compact(x)`. `RomaniaPasaport(x)` is `nil` exactly when `parse(x)` throws.
- `RomaniaPasaport.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | no |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `AB123456` | `nil` |
| `AB12345` | `.length` |
| `0B123456` | `.structure` |
| `§B123456` | `.characters` |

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
2. the code in `Sources/PublicProjectsRomaniaPasaport/RomaniaPasaport.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Romanian passport](https://en.wikipedia.org/wiki/Romanian_passport)
- Lily Design System `romania-pasaport-input` and `romania-pasaport-view` component documentation.
