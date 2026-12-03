# Spec: MyKad Number (NRIC) (Malaysia) — C#

- **Package**: `PublicProjects.MalaysiaKadPengenalan`
- **Source**: [`src/PublicProjects.MalaysiaKadPengenalan/MalaysiaKadPengenalan.cs`](../src/PublicProjects.MalaysiaKadPengenalan/MalaysiaKadPengenalan.cs)
- **Status**: implemented
- **Twin**: the Rust crate `malaysia-kad-pengenalan`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `malaysia-kad-pengenalan` components and validator; [MyKad](https://en.wikipedia.org/wiki/MyKad)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Malaysia |
| ISO 3166 code | `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published |

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

Where a person finds it: Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Normalization

### `MalaysiaKadPengenalan.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `800101-14-5678` | `800101145678` |
| `801301-14-5678` | `801301145678` |
| `800431-14-5678` | `800431145678` |
| `800101-14-567` | `80010114567` |
| `800101-14-567x` | `80010114567x` |
| `990229-14-5678` | `990229145678` |
| `800230-14-5678` | `800230145678` |

## Contract

### `MalaysiaKadPengenalan.Validate(string value) : MalaysiaKadPengenalanError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.
- The rules are tried in this order and the first broken is returned:

1. `MalaysiaKadPengenalanError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `MalaysiaKadPengenalanError.Length`: too few or too many characters once separators are removed.
3. `MalaysiaKadPengenalanError.Date`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `MalaysiaKadPengenalanError.K`).

- `MalaysiaKadPengenalan.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `MalaysiaKadPengenalan.Parse(x)` throws `MalaysiaKadPengenalanException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `MalaysiaKadPengenalan.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `MalaysiaKadPengenalanError.Characters` | `characters that cannot appear in this identifier` | yes |
| `MalaysiaKadPengenalanError.Length` | `the wrong number of characters` | yes |
| `MalaysiaKadPengenalanError.Checksum` | `the check digit or check letter does not match` | no |
| `MalaysiaKadPengenalanError.Date` | `an embedded date that is not a real calendar date` | yes |
| `MalaysiaKadPengenalanError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `800101-14-5678` | `null` |
| `801301-14-5678` | `MalaysiaKadPengenalanError.Date` |
| `800431-14-5678` | `MalaysiaKadPengenalanError.Date` |
| `800101-14-567` | `MalaysiaKadPengenalanError.Length` |
| `800101-14-567x` | `MalaysiaKadPengenalanError.Characters` |
| `990229-14-5678` | `null` |
| `800230-14-5678` | `MalaysiaKadPengenalanError.Date` |
| `§00101-14-5678` | `MalaysiaKadPengenalanError.Characters` |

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
2. the code in `src/PublicProjects.MalaysiaKadPengenalan/MalaysiaKadPengenalan.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` component documentation.
