# Spec: Swiss Social Security Number (AHV/AVS Number) (Switzerland) — Swift

- **Package**: `schweiz-ahv-nummer-with-swift`
- **Source**: [`Sources/PublicProjectsSchweizAhvNummer/SchweizAhvNummer.swift`](../Sources/PublicProjectsSchweizAhvNummer/SchweizAhvNummer.swift)
- **Status**: implemented
- **Twin**: the Rust crate `schweiz-ahv-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `schweiz-ahv-nummer` components and validator; [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera) |
| ISO 3166 code | `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes |

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

Where a person finds it: Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Normalization

### `SchweizAhvNummer.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `756.9217.0769.85` | `7569217076985` |
| `756.9217.0769.84` | `7569217076984` |
| `757.9217.0769.85` | `7579217076985` |
| `756.9217.0769.8` | `756921707698` |
| `756.9217.0769.8x` | `756921707698x` |
| `756.9217.0706.00` | `7569217070600` |
| `755.9217.0769.85` | `7559217076985` |

## Contract

### `SchweizAhvNummer.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).
- The rules are tried in this order and the first broken is returned:

1. `.characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `.length`: too few or too many characters once separators are removed.
3. `.structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `.checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ `ErrorKind.k`, whose `rawValue` is `"K"`).

- `validate` returns either `nil` or an `ErrorKind`.
- `isValid(x)` is true exactly when `validate(x)` is `nil`.
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `SchweizAhvNummer` holding `compact(x)`. `SchweizAhvNummer(x)` is `nil` exactly when `parse(x)` throws.
- `SchweizAhvNummer.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `.characters` | `characters that cannot appear in this identifier` | yes |
| `.length` | `the wrong number of characters` | yes |
| `.checksum` | `the check digit or check letter does not match` | yes |
| `.date` | `an embedded date that is not a real calendar date` | no |
| `.structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `nil` |
| `756.9217.0769.84` | `.checksum` |
| `757.9217.0769.85` | `.structure` |
| `756.9217.0769.8` | `.length` |
| `756.9217.0769.8x` | `.characters` |
| `756.9217.0706.00` | `nil` |
| `755.9217.0769.85` | `.structure` |
| `§56.9217.0769.85` | `.characters` |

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
2. the code in `Sources/PublicProjectsSchweizAhvNummer/SchweizAhvNummer.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` component documentation.
