# Spec: National Identification Card Number (Taiwan) — Swift

- **Package**: `taiwan-guomin-shenfenzheng-tongyi-bianhao-with-swift`
- **Source**: [`Sources/PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao/TaiwanGuominShenfenzhengTongyiBianhao.swift`](../Sources/PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao/TaiwanGuominShenfenzhengTongyiBianhao.swift)
- **Status**: implemented
- **Twin**: the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao` components and validator; [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))

This file is the contract for the package and the source of truth. Where the code, the
Swift doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)) |
| ISO 3166 code | `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Check digit | yes |

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

Where a person finds it: Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Normalization

### `TaiwanGuominShenfenzhengTongyiBianhao.compact(_ value: String) -> String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never traps.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `A123456789` | `A123456789` |

## Contract

### `TaiwanGuominShenfenzhengTongyiBianhao.validate(_ value: String) -> ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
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
- `parse(x)` throws `e` exactly when `validate(x)` returns `e`; otherwise it returns a `TaiwanGuominShenfenzhengTongyiBianhao` holding `compact(x)`. `TaiwanGuominShenfenzhengTongyiBianhao(x)` is `nil` exactly when `parse(x)` throws.
- `TaiwanGuominShenfenzhengTongyiBianhao.value` and `description` give the compact form; encoding writes it as a single string and decoding validates as `parse` does; two values are equal when the UTF-8 bytes of their compact forms are equal, and order by those bytes.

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
| `A123456789` | `nil` |
| `A12345678` | `.length` |
| `0123456789` | `.structure` |
| `B123456789` | `.checksum` |
| `§123456789` | `.characters` |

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
2. the code in `Sources/PublicProjectsTaiwanGuominShenfenzhengTongyiBianhao/TaiwanGuominShenfenzhengTongyiBianhao.swift`, and the Rust twin's;
3. the Swift doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` component documentation.
