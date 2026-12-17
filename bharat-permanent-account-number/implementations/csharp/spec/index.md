# Spec: Permanent Account Number (PAN) (India) — C#

- **Package**: `PublicProjects.BharatPermanentAccountNumber`
- **Source**: [`src/PublicProjects.BharatPermanentAccountNumber/BharatPermanentAccountNumber.cs`](../src/PublicProjects.BharatPermanentAccountNumber/BharatPermanentAccountNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-permanent-account-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-permanent-account-number` components and validator; [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published |

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

Where a person finds it: Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Normalization

### `BharatPermanentAccountNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `ABCPE1234F` | `ABCPE1234F` |

## Contract

### `BharatPermanentAccountNumber.Validate(string value) : BharatPermanentAccountNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `BharatPermanentAccountNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BharatPermanentAccountNumberError.Length`: too few or too many characters once separators are removed.
3. `BharatPermanentAccountNumberError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `BharatPermanentAccountNumberError.K`).

- `BharatPermanentAccountNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `BharatPermanentAccountNumber.Parse(x)` throws `BharatPermanentAccountNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `BharatPermanentAccountNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BharatPermanentAccountNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `BharatPermanentAccountNumberError.Length` | `the wrong number of characters` | yes |
| `BharatPermanentAccountNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `BharatPermanentAccountNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `BharatPermanentAccountNumberError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `ABCPE1234F` | `null` |
| `ABCPE1234` | `BharatPermanentAccountNumberError.Length` |
| `ABCPE12345` | `BharatPermanentAccountNumberError.Structure` |
| `ABCXE1234F` | `BharatPermanentAccountNumberError.Structure` |
| `ABCPE0000F` | `BharatPermanentAccountNumberError.Structure` |
| `ABCCE1234F` | `null` |
| `§BCPE1234F` | `BharatPermanentAccountNumberError.Characters` |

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
2. the code in `src/PublicProjects.BharatPermanentAccountNumber/BharatPermanentAccountNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` component documentation.
