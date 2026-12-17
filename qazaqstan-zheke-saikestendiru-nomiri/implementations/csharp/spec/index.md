# Spec: Individual Identification Number (IIN) (Kazakhstan) — C#

- **Package**: `PublicProjects.QazaqstanZhekeSaikestendiruNomiri`
- **Source**: [`src/PublicProjects.QazaqstanZhekeSaikestendiruNomiri/QazaqstanZhekeSaikestendiruNomiri.cs`](../src/PublicProjects.QazaqstanZhekeSaikestendiruNomiri/QazaqstanZhekeSaikestendiruNomiri.cs)
- **Status**: implemented
- **Twin**: the Rust crate `qazaqstan-zheke-saikestendiru-nomiri`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `qazaqstan-zheke-saikestendiru-nomiri` components and validator; [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)) |
| ISO 3166 code | `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes |

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

Where a person finds it: Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Normalization

### `QazaqstanZhekeSaikestendiruNomiri.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `950101300016` | `950101300016` |

## Contract

### `QazaqstanZhekeSaikestendiruNomiri.Validate(string value) : QazaqstanZhekeSaikestendiruNomiriError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.
- The rules are tried in this order and the first broken is returned:

1. `QazaqstanZhekeSaikestendiruNomiriError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `QazaqstanZhekeSaikestendiruNomiriError.Length`: too few or too many characters once separators are removed.
3. `QazaqstanZhekeSaikestendiruNomiriError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `QazaqstanZhekeSaikestendiruNomiriError.Date`: the embedded date of birth is not a real calendar date.
5. `QazaqstanZhekeSaikestendiruNomiriError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `QazaqstanZhekeSaikestendiruNomiriError.K`).

- `QazaqstanZhekeSaikestendiruNomiri.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `QazaqstanZhekeSaikestendiruNomiri.Parse(x)` throws `QazaqstanZhekeSaikestendiruNomiriException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `QazaqstanZhekeSaikestendiruNomiri.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `QazaqstanZhekeSaikestendiruNomiriError.Characters` | `characters that cannot appear in this identifier` | yes |
| `QazaqstanZhekeSaikestendiruNomiriError.Length` | `the wrong number of characters` | yes |
| `QazaqstanZhekeSaikestendiruNomiriError.Checksum` | `the check digit or check letter does not match` | yes |
| `QazaqstanZhekeSaikestendiruNomiriError.Date` | `an embedded date that is not a real calendar date` | yes |
| `QazaqstanZhekeSaikestendiruNomiriError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `950101300016` | `null` |
| `850101701234` | `QazaqstanZhekeSaikestendiruNomiriError.Structure` |
| `851301501234` | `QazaqstanZhekeSaikestendiruNomiriError.Date` |
| `8501015012` | `QazaqstanZhekeSaikestendiruNomiriError.Length` |
| `050101300016` | `QazaqstanZhekeSaikestendiruNomiriError.Checksum` |
| `§50101300016` | `QazaqstanZhekeSaikestendiruNomiriError.Characters` |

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
2. the code in `src/PublicProjects.QazaqstanZhekeSaikestendiruNomiri/QazaqstanZhekeSaikestendiruNomiri.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` component documentation.
