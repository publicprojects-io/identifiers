# Spec: Social Insurance Number (SVNR) (Austria) — C#

- **Package**: `PublicProjects.OsterreichSozialversicherungsnummer`
- **Source**: [`src/PublicProjects.OsterreichSozialversicherungsnummer/OsterreichSozialversicherungsnummer.cs`](../src/PublicProjects.OsterreichSozialversicherungsnummer/OsterreichSozialversicherungsnummer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `osterreich-sozialversicherungsnummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `osterreich-sozialversicherungsnummer` components and validator; [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Austria (Österreich) |
| ISO 3166 code | `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes |

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

Where a person finds it: Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Normalization

### `OsterreichSozialversicherungsnummer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1237 010180` | `1237010180` |
| `1238 010180` | `1238010180` |
| `1237 320180` | `1237320180` |
| `1237 01018` | `123701018` |

## Contract

### `OsterreichSozialversicherungsnummer.Validate(string value) : OsterreichSozialversicherungsnummerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.
- The rules are tried in this order and the first broken is returned:

1. `OsterreichSozialversicherungsnummerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `OsterreichSozialversicherungsnummerError.Length`: too few or too many characters once separators are removed.
3. `OsterreichSozialversicherungsnummerError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `OsterreichSozialversicherungsnummerError.Date`: the embedded date of birth is not a real calendar date.
5. `OsterreichSozialversicherungsnummerError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `OsterreichSozialversicherungsnummerError.K`).

- `OsterreichSozialversicherungsnummer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `OsterreichSozialversicherungsnummer.Parse(x)` throws `OsterreichSozialversicherungsnummerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `OsterreichSozialversicherungsnummer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `OsterreichSozialversicherungsnummerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `OsterreichSozialversicherungsnummerError.Length` | `the wrong number of characters` | yes |
| `OsterreichSozialversicherungsnummerError.Checksum` | `the check digit or check letter does not match` | yes |
| `OsterreichSozialversicherungsnummerError.Date` | `an embedded date that is not a real calendar date` | yes |
| `OsterreichSozialversicherungsnummerError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1237 010180` | `null` |
| `1238 010180` | `OsterreichSozialversicherungsnummerError.Checksum` |
| `1237 320180` | `OsterreichSozialversicherungsnummerError.Date` |
| `1237 01018` | `OsterreichSozialversicherungsnummerError.Length` |
| `0237010180` | `OsterreichSozialversicherungsnummerError.Structure` |
| `§237 010180` | `OsterreichSozialversicherungsnummerError.Characters` |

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
2. the code in `src/PublicProjects.OsterreichSozialversicherungsnummer/OsterreichSozialversicherungsnummer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` component documentation.
