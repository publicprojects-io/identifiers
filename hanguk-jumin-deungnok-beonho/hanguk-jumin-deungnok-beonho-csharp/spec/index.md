# Spec: Resident Registration Number (RRN) (South Korea) — C#

- **Package**: `PublicProjects.HangukJuminDeungnokBeonho`
- **Source**: [`src/PublicProjects.HangukJuminDeungnokBeonho/HangukJuminDeungnokBeonho.cs`](../src/PublicProjects.HangukJuminDeungnokBeonho/HangukJuminDeungnokBeonho.cs)
- **Status**: implemented
- **Twin**: the Rust crate `hanguk-jumin-deungnok-beonho`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `hanguk-jumin-deungnok-beonho` components and validator; [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)) |
| ISO 3166 code | `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Check digit | none published |

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

Where a person finds it: Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Normalization

### `HangukJuminDeungnokBeonho.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `800101-1234567` | `8001011234567` |
| `000229-3000000` | `0002293000000` |
| `000229-1000000` | `0002291000000` |

## Contract

### `HangukJuminDeungnokBeonho.Validate(string value) : HangukJuminDeungnokBeonhoError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.
- The rules are tried in this order and the first broken is returned:

1. `HangukJuminDeungnokBeonhoError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `HangukJuminDeungnokBeonhoError.Length`: too few or too many characters once separators are removed.
3. `HangukJuminDeungnokBeonhoError.Date`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `HangukJuminDeungnokBeonhoError.K`).

- `HangukJuminDeungnokBeonho.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `HangukJuminDeungnokBeonho.Parse(x)` throws `HangukJuminDeungnokBeonhoException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `HangukJuminDeungnokBeonho.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `HangukJuminDeungnokBeonhoError.Characters` | `characters that cannot appear in this identifier` | yes |
| `HangukJuminDeungnokBeonhoError.Length` | `the wrong number of characters` | yes |
| `HangukJuminDeungnokBeonhoError.Checksum` | `the check digit or check letter does not match` | no |
| `HangukJuminDeungnokBeonhoError.Date` | `an embedded date that is not a real calendar date` | yes |
| `HangukJuminDeungnokBeonhoError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `800101-1234567` | `null` |
| `000229-3000000` | `null` |
| `000229-1000000` | `HangukJuminDeungnokBeonhoError.Date` |
| `800101123456` | `HangukJuminDeungnokBeonhoError.Length` |
| `§00101-1234567` | `HangukJuminDeungnokBeonhoError.Characters` |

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
2. the code in `src/PublicProjects.HangukJuminDeungnokBeonho/HangukJuminDeungnokBeonho.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` component documentation.
