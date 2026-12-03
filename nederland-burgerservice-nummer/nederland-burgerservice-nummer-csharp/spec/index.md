# Spec: Citizen Service Number (BSN) (Netherlands) — C#

- **Package**: `PublicProjects.NederlandBurgerserviceNummer`
- **Source**: [`src/PublicProjects.NederlandBurgerserviceNummer/NederlandBurgerserviceNummer.cs`](../src/PublicProjects.NederlandBurgerserviceNummer/NederlandBurgerserviceNummer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `nederland-burgerservice-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nederland-burgerservice-nummer` components and validator; [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Netherlands (Nederland) |
| ISO 3166 code | `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes |

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

Where a person finds it: Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Normalization

### `NederlandBurgerserviceNummer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `111222333` | `111222333` |

## Contract

### `NederlandBurgerserviceNummer.Validate(string value) : NederlandBurgerserviceNummerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
- The rules are tried in this order and the first broken is returned:

1. `NederlandBurgerserviceNummerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NederlandBurgerserviceNummerError.Length`: too few or too many characters once separators are removed.
3. `NederlandBurgerserviceNummerError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `NederlandBurgerserviceNummerError.K`).

- `NederlandBurgerserviceNummer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `NederlandBurgerserviceNummer.Parse(x)` throws `NederlandBurgerserviceNummerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `NederlandBurgerserviceNummer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NederlandBurgerserviceNummerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `NederlandBurgerserviceNummerError.Length` | `the wrong number of characters` | yes |
| `NederlandBurgerserviceNummerError.Checksum` | `the check digit or check letter does not match` | yes |
| `NederlandBurgerserviceNummerError.Date` | `an embedded date that is not a real calendar date` | no |
| `NederlandBurgerserviceNummerError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `111222333` | `null` |
| `111222334` | `NederlandBurgerserviceNummerError.Checksum` |
| `000000000` | `NederlandBurgerserviceNummerError.Checksum` |
| `11122233` | `NederlandBurgerserviceNummerError.Length` |
| `11122233a` | `NederlandBurgerserviceNummerError.Characters` |
| `§11222333` | `NederlandBurgerserviceNummerError.Characters` |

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
2. the code in `src/PublicProjects.NederlandBurgerserviceNummer/NederlandBurgerserviceNummer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` component documentation.
