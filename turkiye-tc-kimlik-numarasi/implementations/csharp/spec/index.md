# Spec: Turkish Republic Identity Number (Turkey) — C#

- **Package**: `PublicProjects.TurkiyeTcKimlikNumarasi`
- **Source**: [`src/PublicProjects.TurkiyeTcKimlikNumarasi/TurkiyeTcKimlikNumarasi.cs`](../src/PublicProjects.TurkiyeTcKimlikNumarasi/TurkiyeTcKimlikNumarasi.cs)
- **Status**: implemented
- **Twin**: the Rust crate `turkiye-tc-kimlik-numarasi`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `turkiye-tc-kimlik-numarasi` components and validator; [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Turkey (Türkiye) |
| ISO 3166 code | `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes |

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

Where a person finds it: Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Normalization

### `TurkiyeTcKimlikNumarasi.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `10000000146` | `10000000146` |

## Contract

### `TurkiyeTcKimlikNumarasi.Validate(string value) : TurkiyeTcKimlikNumarasiError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `TurkiyeTcKimlikNumarasiError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `TurkiyeTcKimlikNumarasiError.Length`: too few or too many characters once separators are removed.
3. `TurkiyeTcKimlikNumarasiError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `TurkiyeTcKimlikNumarasiError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `TurkiyeTcKimlikNumarasiError.K`).

- `TurkiyeTcKimlikNumarasi.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `TurkiyeTcKimlikNumarasi.Parse(x)` throws `TurkiyeTcKimlikNumarasiException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `TurkiyeTcKimlikNumarasi.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `TurkiyeTcKimlikNumarasiError.Characters` | `characters that cannot appear in this identifier` | yes |
| `TurkiyeTcKimlikNumarasiError.Length` | `the wrong number of characters` | yes |
| `TurkiyeTcKimlikNumarasiError.Checksum` | `the check digit or check letter does not match` | yes |
| `TurkiyeTcKimlikNumarasiError.Date` | `an embedded date that is not a real calendar date` | no |
| `TurkiyeTcKimlikNumarasiError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `10000000146` | `null` |
| `1234567890` | `TurkiyeTcKimlikNumarasiError.Length` |
| `1234567890x` | `TurkiyeTcKimlikNumarasiError.Characters` |
| `00000000146` | `TurkiyeTcKimlikNumarasiError.Structure` |
| `20000000146` | `TurkiyeTcKimlikNumarasiError.Checksum` |
| `§0000000146` | `TurkiyeTcKimlikNumarasiError.Characters` |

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
2. the code in `src/PublicProjects.TurkiyeTcKimlikNumarasi/TurkiyeTcKimlikNumarasi.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` component documentation.
