# Spec: Personal Number (Georgia) — C#

- **Package**: `PublicProjects.SakartveloPiradiNomeri`
- **Source**: [`src/PublicProjects.SakartveloPiradiNomeri/SakartveloPiradiNomeri.cs`](../src/PublicProjects.SakartveloPiradiNomeri/SakartveloPiradiNomeri.cs)
- **Status**: implemented
- **Twin**: the Rust crate `sakartvelo-piradi-nomeri`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `sakartvelo-piradi-nomeri` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)) |
| ISO 3166 code | `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published |

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

Where a person finds it: Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Normalization

### `SakartveloPiradiNomeri.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `01001012345` | `01001012345` |

## Contract

### `SakartveloPiradiNomeri.Validate(string value) : SakartveloPiradiNomeriError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.
- The rules are tried in this order and the first broken is returned:

1. `SakartveloPiradiNomeriError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `SakartveloPiradiNomeriError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `SakartveloPiradiNomeriError.K`).

- `SakartveloPiradiNomeri.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `SakartveloPiradiNomeri.Parse(x)` throws `SakartveloPiradiNomeriException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `SakartveloPiradiNomeri.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `SakartveloPiradiNomeriError.Characters` | `characters that cannot appear in this identifier` | yes |
| `SakartveloPiradiNomeriError.Length` | `the wrong number of characters` | yes |
| `SakartveloPiradiNomeriError.Checksum` | `the check digit or check letter does not match` | no |
| `SakartveloPiradiNomeriError.Date` | `an embedded date that is not a real calendar date` | no |
| `SakartveloPiradiNomeriError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `01001012345` | `null` |
| `0100101234` | `SakartveloPiradiNomeriError.Length` |
| `§1001012345` | `SakartveloPiradiNomeriError.Characters` |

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
2. the code in `src/PublicProjects.SakartveloPiradiNomeri/SakartveloPiradiNomeri.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` component documentation.
