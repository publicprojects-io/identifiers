# Spec: Social Security Identification Sign (TAJ) (Hungary) — C#

- **Package**: `PublicProjects.MagyarorszagTajSzam`
- **Source**: [`src/PublicProjects.MagyarorszagTajSzam/MagyarorszagTajSzam.cs`](../src/PublicProjects.MagyarorszagTajSzam/MagyarorszagTajSzam.cs)
- **Status**: implemented
- **Twin**: the Rust crate `magyarorszag-taj-szam`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `magyarorszag-taj-szam` components and validator; [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Hungary (Magyarország) |
| ISO 3166 code | `HU` |
| Identifier | Social Security Identification Sign (TAJ) |
| Native name | Társadalombiztosítási Azonosító Jel (TAJ) |
| Check digit | yes |

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

Where a person finds it: Printed on the TAJ card and required at every doctor visit, pharmacy, and hospital admission under Hungary's National Health Insurance Fund (NEAK).

## Format

Nine digits, displayed as SSS SSS SSK. The first eight digits are a simple issued-in-order serial number; the ninth is a check digit computed by multiplying the first eight digits by alternating weights 3 and 7, summing the products, and taking the result Modulus 10 — an algorithm unique to Hungary, distinct from Luhn.

## Normalization

### `MagyarorszagTajSzam.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `111 111 110` | `111111110` |
| `123 456 788` | `123456788` |
| `123 456 789` | `123456789` |
| `123 456 78` | `12345678` |
| `123 456 78x` | `12345678x` |
| `111 111 111` | `111111111` |

## Contract

### `MagyarorszagTajSzam.Validate(string value) : MagyarorszagTajSzamError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits, the ninth the sum of the first eight times 3 and 7 alternately, modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `MagyarorszagTajSzamError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `MagyarorszagTajSzamError.Length`: too few or too many characters once separators are removed.
3. `MagyarorszagTajSzamError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `MagyarorszagTajSzamError.K`).

- `MagyarorszagTajSzam.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `MagyarorszagTajSzam.Parse(x)` throws `MagyarorszagTajSzamException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `MagyarorszagTajSzam.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `MagyarorszagTajSzamError.Characters` | `characters that cannot appear in this identifier` | yes |
| `MagyarorszagTajSzamError.Length` | `the wrong number of characters` | yes |
| `MagyarorszagTajSzamError.Checksum` | `the check digit or check letter does not match` | yes |
| `MagyarorszagTajSzamError.Date` | `an embedded date that is not a real calendar date` | no |
| `MagyarorszagTajSzamError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `111 111 110` | `null` |
| `123 456 788` | `null` |
| `123 456 789` | `MagyarorszagTajSzamError.Checksum` |
| `123 456 78` | `MagyarorszagTajSzamError.Length` |
| `123 456 78x` | `MagyarorszagTajSzamError.Characters` |
| `111 111 111` | `MagyarorszagTajSzamError.Checksum` |
| `§11 111 110` | `MagyarorszagTajSzamError.Characters` |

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
2. the code in `src/PublicProjects.MagyarorszagTajSzam/MagyarorszagTajSzam.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Társadalombiztosítási azonosító jel](https://hu.wikipedia.org/wiki/T%C3%A1rsadalombiztos%C3%ADt%C3%A1si_azonos%C3%ADt%C3%B3_jel)
- Lily Design System `magyarorszag-taj-szam-input` and `magyarorszag-taj-szam-view` component documentation.
