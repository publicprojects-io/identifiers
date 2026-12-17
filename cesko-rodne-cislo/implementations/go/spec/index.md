# Spec: Birth Number / National Identification Number (Czech Republic) — Go

- **Package**: `github.com/publicprojects-io/cesko-rodne-cislo/implementations/go`
- **Source**: [`cesko_rodne_cislo.go`](../cesko_rodne_cislo.go)
- **Status**: implemented
- **Twin**: the Rust crate `cesko-rodne-cislo`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `cesko-rodne-cislo` components and validator; [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)

This file is the contract for the package and the source of truth. Where the code, the
Go doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Czech Republic (Česko) |
| ISO 3166 code | `CZ` |
| Identifier | Birth Number / National Identification Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes |

Nine- or ten-digit number in the form YYXXDD/SSSC: YY is the last two digits of the year of birth; XX is the month of birth (01–12 for men, 51–62 for women, with +70 used when serial numbers run out); DD is the day; SSS is a serial number; and C is a check digit (omitted for people born before 1 January 1954). A ten-digit number must be divisible by 11.

Where a person finds it: Birth certificate, national ID card (občanský průkaz), driving licence, and health-insurance card.

## Format

nine or ten digits in the format YYXXDD/SSSC where XX=MM for males and MM+50 for females; the ten-digit form ends in a check digit and is usually divisible by 11.

## Normalization

### `Compact(value string) string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never panics.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `736028/5163` | `7360285163` |
| `710319/2745` | `7103192745` |
| `535319/123` | `535319123` |
| `710319/2746` | `7103192746` |
| `711319/2745` | `7113192745` |
| `710319/123` | `710319123` |
| `530101/123` | `530101123` |
| `540101/123` | `540101123` |
| `047101/0012` | `0471010012` |
| `800101/0040` | `8001010040` |
| `010229/0016` | `0102290016` |
| `736028/5164` | `7360285164` |

## Contract

### `Validate(value string) error`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `Date`: the embedded date of birth is not a real calendar date.
5. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`).

- `Validate` returns either `nil` or an `ErrorKind` value.
- `IsValid(x)` is true exactly when `Validate(x)` is nil.
- `Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `CeskoRodneCislo` holding `Compact(x)`.
- `CeskoRodneCislo.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.
- The zero `CeskoRodneCislo` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | yes |
| `Date` | `an embedded date that is not a real calendar date` | yes |
| `Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `736028/5163` | `nil` |
| `710319/2745` | `nil` |
| `535319/123` | `nil` |
| `710319/2746` | `cesko_rodne_cislo.Checksum` |
| `711319/2745` | `cesko_rodne_cislo.Date` |
| `710319/123` | `cesko_rodne_cislo.Structure` |
| `71031927` | `cesko_rodne_cislo.Length` |
| `530101/123` | `nil` |
| `540101/123` | `cesko_rodne_cislo.Structure` |
| `047101/0012` | `nil` |
| `800101/0040` | `nil` |
| `010229/0016` | `cesko_rodne_cislo.Date` |
| `736028/5164` | `cesko_rodne_cislo.Checksum` |
| `§36028/5163` | `cesko_rodne_cislo.Characters` |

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
2. the code in `cesko_rodne_cislo.go`, and the Rust twin's;
3. the Go doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Czech Republic](https://en.wikipedia.org/wiki/National_identification_number#Czech_Republic)
- Lily Design System `cesko-rodne-cislo-input` and `cesko-rodne-cislo-view` component documentation.
