# Spec: National Passport Number (Netherlands) — C#

- **Package**: `PublicProjects.NederlandPaspoortNummer`
- **Source**: [`src/PublicProjects.NederlandPaspoortNummer/NederlandPaspoortNummer.cs`](../src/PublicProjects.NederlandPaspoortNummer/NederlandPaspoortNummer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `nederland-paspoort-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nederland-paspoort-nummer` components and validator; [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Netherlands (Nederland) |
| ISO 3166 code | `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Check digit | none published |

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

Where a person finds it: Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

## Format

9 characters: positions 1-2 [A-Z] except 'O', positions 3-8 [A-Z 0-9] except 'O', position 9 [0-9].

## Normalization

### `NederlandPaspoortNummer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `SPECI2014` | `SPECI2014` |

## Contract

### `NederlandPaspoortNummer.Validate(string value) : NederlandPaspoortNummerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is never used (the digit 0 is). No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `NederlandPaspoortNummerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NederlandPaspoortNummerError.Length`: too few or too many characters once separators are removed.
3. `NederlandPaspoortNummerError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `NederlandPaspoortNummerError.K`).

- `NederlandPaspoortNummer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `NederlandPaspoortNummer.Parse(x)` throws `NederlandPaspoortNummerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `NederlandPaspoortNummer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NederlandPaspoortNummerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `NederlandPaspoortNummerError.Length` | `the wrong number of characters` | yes |
| `NederlandPaspoortNummerError.Checksum` | `the check digit or check letter does not match` | no |
| `NederlandPaspoortNummerError.Date` | `an embedded date that is not a real calendar date` | no |
| `NederlandPaspoortNummerError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `SPECI2014` | `null` |
| `SPOCI2014` | `NederlandPaspoortNummerError.Structure` |
| `S1ECI2014` | `NederlandPaspoortNummerError.Structure` |
| `SPECI201X` | `NederlandPaspoortNummerError.Structure` |
| `SPECI201` | `NederlandPaspoortNummerError.Length` |
| `§PECI2014` | `NederlandPaspoortNummerError.Characters` |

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
2. the code in `src/PublicProjects.NederlandPaspoortNummer/NederlandPaspoortNummer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
- Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` component documentation.
