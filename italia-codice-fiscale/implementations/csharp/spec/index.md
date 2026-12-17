# Spec: Italian Fiscal Code (CF) (Italy) — C#

- **Package**: `PublicProjects.ItaliaCodiceFiscale`
- **Source**: [`src/PublicProjects.ItaliaCodiceFiscale/ItaliaCodiceFiscale.cs`](../src/PublicProjects.ItaliaCodiceFiscale/ItaliaCodiceFiscale.cs)
- **Status**: implemented
- **Twin**: the Rust crate `italia-codice-fiscale`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `italia-codice-fiscale` components and validator; [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Italy (Italia) |
| ISO 3166 code | `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes |

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

Where a person finds it: Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Normalization

### `ItaliaCodiceFiscale.Compact(string value) : string`

- The identifier as the validator reads it: separators removed (removes spaces only); nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `RSSMRA85T10A562S` | `RSSMRA85T10A562S` |

## Contract

### `ItaliaCodiceFiscale.Validate(string value) : ItaliaCodiceFiscaleError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.
- The rules are tried in this order and the first broken is returned:

1. `ItaliaCodiceFiscaleError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ItaliaCodiceFiscaleError.Length`: too few or too many characters once separators are removed.
3. `ItaliaCodiceFiscaleError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ItaliaCodiceFiscaleError.Date`: the embedded date of birth is not a real calendar date.
5. `ItaliaCodiceFiscaleError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ItaliaCodiceFiscaleError.K`).

- `ItaliaCodiceFiscale.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `ItaliaCodiceFiscale.Parse(x)` throws `ItaliaCodiceFiscaleException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `ItaliaCodiceFiscale.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ItaliaCodiceFiscaleError.Characters` | `characters that cannot appear in this identifier` | yes |
| `ItaliaCodiceFiscaleError.Length` | `the wrong number of characters` | yes |
| `ItaliaCodiceFiscaleError.Checksum` | `the check digit or check letter does not match` | yes |
| `ItaliaCodiceFiscaleError.Date` | `an embedded date that is not a real calendar date` | yes |
| `ItaliaCodiceFiscaleError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `null` |
| `RSSMRA85T10A562T` | `ItaliaCodiceFiscaleError.Checksum` |
| `RSSMRA85F10A562S` | `ItaliaCodiceFiscaleError.Date` |
| `RSSMRA85T32A562S` | `ItaliaCodiceFiscaleError.Date` |
| `1SSMRA85T10A562S` | `ItaliaCodiceFiscaleError.Structure` |
| `RSSMRA85T10A562` | `ItaliaCodiceFiscaleError.Length` |
| `rssmra85t10a562s` | `ItaliaCodiceFiscaleError.Characters` |
| `RSSMRA62B25E205I` | `null` |
| `RSSMRA62B25E205Y` | `ItaliaCodiceFiscaleError.Checksum` |
| `RSSMRA85T50A562W` | `null` |
| `RSSMRA85T10A56NH` | `null` |
| `RSSMRA85G10A562S` | `ItaliaCodiceFiscaleError.Date` |
| `RSSMRA85B70A562S` | `ItaliaCodiceFiscaleError.Date` |
| `RSSMRA85T101562S` | `ItaliaCodiceFiscaleError.Structure` |
| `§SSMRA85T10A562S` | `ItaliaCodiceFiscaleError.Characters` |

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
2. the code in `src/PublicProjects.ItaliaCodiceFiscale/ItaliaCodiceFiscale.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` component documentation.
