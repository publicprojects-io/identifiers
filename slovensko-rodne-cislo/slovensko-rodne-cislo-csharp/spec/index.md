# Spec: Birth Number / Personal Number (Slovakia) — C#

- **Package**: `PublicProjects.SlovenskoRodneCislo`
- **Source**: [`src/PublicProjects.SlovenskoRodneCislo/SlovenskoRodneCislo.cs`](../src/PublicProjects.SlovenskoRodneCislo/SlovenskoRodneCislo.cs)
- **Status**: implemented
- **Twin**: the Rust crate `slovensko-rodne-cislo`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `slovensko-rodne-cislo` components and validator; [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Slovakia (Slovensko) |
| ISO 3166 code | `SK` |
| Identifier | Birth Number / Personal Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes |

Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number distinguishing persons born on the same date, and X is a check digit such that the entire number is divisible by 11.

Where a person finds it: Birth certificate (rodný list), national ID card (občiansky preukaz), driving licence, and other personal documents.

## Format

10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check digit and the whole number is divisible by 11.

## Normalization

### `SlovenskoRodneCislo.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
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

### `SlovenskoRodneCislo.Validate(string value) : SlovenskoRodneCisloError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.
- The rules are tried in this order and the first broken is returned:

1. `SlovenskoRodneCisloError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SlovenskoRodneCisloError.Length`: too few or too many characters once separators are removed.
3. `SlovenskoRodneCisloError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `SlovenskoRodneCisloError.Date`: the embedded date of birth is not a real calendar date.
5. `SlovenskoRodneCisloError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `SlovenskoRodneCisloError.K`).

- `SlovenskoRodneCislo.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `SlovenskoRodneCislo.Parse(x)` throws `SlovenskoRodneCisloException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `SlovenskoRodneCislo.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SlovenskoRodneCisloError.Characters` | `characters that cannot appear in this identifier` | yes |
| `SlovenskoRodneCisloError.Length` | `the wrong number of characters` | yes |
| `SlovenskoRodneCisloError.Checksum` | `the check digit or check letter does not match` | yes |
| `SlovenskoRodneCisloError.Date` | `an embedded date that is not a real calendar date` | yes |
| `SlovenskoRodneCisloError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `736028/5163` | `null` |
| `710319/2745` | `null` |
| `535319/123` | `null` |
| `710319/2746` | `SlovenskoRodneCisloError.Checksum` |
| `711319/2745` | `SlovenskoRodneCisloError.Date` |
| `710319/123` | `SlovenskoRodneCisloError.Structure` |
| `71031927` | `SlovenskoRodneCisloError.Length` |
| `530101/123` | `null` |
| `540101/123` | `SlovenskoRodneCisloError.Structure` |
| `047101/0012` | `null` |
| `800101/0040` | `null` |
| `010229/0016` | `SlovenskoRodneCisloError.Date` |
| `736028/5164` | `SlovenskoRodneCisloError.Checksum` |
| `§36028/5163` | `SlovenskoRodneCisloError.Characters` |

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
2. the code in `src/PublicProjects.SlovenskoRodneCislo/SlovenskoRodneCislo.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)
- Lily Design System `slovensko-rodne-cislo-input` and `slovensko-rodne-cislo-view` component documentation.
