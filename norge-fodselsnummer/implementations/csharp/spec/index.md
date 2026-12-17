# Spec: Birth Number / 11-digit Personal ID (Norway) — C#

- **Package**: `PublicProjects.NorgeFodselsnummer`
- **Source**: [`src/PublicProjects.NorgeFodselsnummer/NorgeFodselsnummer.cs`](../src/PublicProjects.NorgeFodselsnummer/NorgeFodselsnummer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `norge-fodselsnummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `norge-fodselsnummer` components and validator; [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Norway (Norge) |
| ISO 3166 code | `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes |

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

Where a person finds it: Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Normalization

### `NorgeFodselsnummer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `01010750160` | `01010750160` |

## Contract

### `NorgeFodselsnummer.Validate(string value) : NorgeFodselsnummerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.
- The rules are tried in this order and the first broken is returned:

1. `NorgeFodselsnummerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NorgeFodselsnummerError.Length`: too few or too many characters once separators are removed.
3. `NorgeFodselsnummerError.Date`: the embedded date of birth is not a real calendar date.
4. `NorgeFodselsnummerError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `NorgeFodselsnummerError.K`).

- `NorgeFodselsnummer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `NorgeFodselsnummer.Parse(x)` throws `NorgeFodselsnummerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `NorgeFodselsnummer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NorgeFodselsnummerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `NorgeFodselsnummerError.Length` | `the wrong number of characters` | yes |
| `NorgeFodselsnummerError.Checksum` | `the check digit or check letter does not match` | yes |
| `NorgeFodselsnummerError.Date` | `an embedded date that is not a real calendar date` | yes |
| `NorgeFodselsnummerError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `01010750160` | `null` |
| `0101851000` | `NorgeFodselsnummerError.Length` |
| `0101851000x` | `NorgeFodselsnummerError.Characters` |
| `81010750160` | `NorgeFodselsnummerError.Date` |
| `11010750160` | `NorgeFodselsnummerError.Checksum` |
| `§1010750160` | `NorgeFodselsnummerError.Characters` |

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
2. the code in `src/PublicProjects.NorgeFodselsnummer/NorgeFodselsnummer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` component documentation.
