# Spec: Qatar ID Number (QID) (Qatar) — C#

- **Package**: `PublicProjects.QatarAlRaqmAlShakhsi`
- **Source**: [`src/PublicProjects.QatarAlRaqmAlShakhsi/QatarAlRaqmAlShakhsi.cs`](../src/PublicProjects.QatarAlRaqmAlShakhsi/QatarAlRaqmAlShakhsi.cs)
- **Status**: implemented
- **Twin**: the Rust crate `qatar-al-raqm-al-shakhsi`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `qatar-al-raqm-al-shakhsi` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)) |
| ISO 3166 code | `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Check digit | none published |

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

Where a person finds it: Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

## Format

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Normalization

### `QatarAlRaqmAlShakhsi.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `28563412345` | `28563412345` |

## Contract

### `QatarAlRaqmAlShakhsi.Validate(string value) : QatarAlRaqmAlShakhsiError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `QatarAlRaqmAlShakhsiError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `QatarAlRaqmAlShakhsiError.Length`: too few or too many characters once separators are removed.
3. `QatarAlRaqmAlShakhsiError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `QatarAlRaqmAlShakhsiError.K`).

- `QatarAlRaqmAlShakhsi.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `QatarAlRaqmAlShakhsi.Parse(x)` throws `QatarAlRaqmAlShakhsiException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `QatarAlRaqmAlShakhsi.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `QatarAlRaqmAlShakhsiError.Characters` | `characters that cannot appear in this identifier` | yes |
| `QatarAlRaqmAlShakhsiError.Length` | `the wrong number of characters` | yes |
| `QatarAlRaqmAlShakhsiError.Checksum` | `the check digit or check letter does not match` | no |
| `QatarAlRaqmAlShakhsiError.Date` | `an embedded date that is not a real calendar date` | no |
| `QatarAlRaqmAlShakhsiError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `28563412345` | `null` |
| `2856341234` | `QatarAlRaqmAlShakhsiError.Length` |
| `18563412345` | `QatarAlRaqmAlShakhsiError.Structure` |
| `§8563412345` | `QatarAlRaqmAlShakhsiError.Characters` |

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
2. the code in `src/PublicProjects.QatarAlRaqmAlShakhsi/QatarAlRaqmAlShakhsi.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` component documentation.
