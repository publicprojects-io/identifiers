# Spec: National Number (Libya) — C#

- **Package**: `PublicProjects.LibyaAlRaqmAlWatani`
- **Source**: [`src/PublicProjects.LibyaAlRaqmAlWatani/LibyaAlRaqmAlWatani.cs`](../src/PublicProjects.LibyaAlRaqmAlWatani/LibyaAlRaqmAlWatani.cs)
- **Status**: implemented
- **Twin**: the Rust crate `libya-al-raqm-al-watani`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `libya-al-raqm-al-watani` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)) |
| ISO 3166 code | `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
| Check digit | none published |

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

Where a person finds it: Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

## Format

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Normalization

### `LibyaAlRaqmAlWatani.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `119800012345` | `119800012345` |

## Contract

### `LibyaAlRaqmAlWatani.Validate(string value) : LibyaAlRaqmAlWataniError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `LibyaAlRaqmAlWataniError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LibyaAlRaqmAlWataniError.Length`: too few or too many characters once separators are removed.
3. `LibyaAlRaqmAlWataniError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `LibyaAlRaqmAlWataniError.K`).

- `LibyaAlRaqmAlWatani.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `LibyaAlRaqmAlWatani.Parse(x)` throws `LibyaAlRaqmAlWataniException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `LibyaAlRaqmAlWatani.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LibyaAlRaqmAlWataniError.Characters` | `characters that cannot appear in this identifier` | yes |
| `LibyaAlRaqmAlWataniError.Length` | `the wrong number of characters` | yes |
| `LibyaAlRaqmAlWataniError.Checksum` | `the check digit or check letter does not match` | no |
| `LibyaAlRaqmAlWataniError.Date` | `an embedded date that is not a real calendar date` | no |
| `LibyaAlRaqmAlWataniError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `119800012345` | `null` |
| `11980001234` | `LibyaAlRaqmAlWataniError.Length` |
| `319800012345` | `LibyaAlRaqmAlWataniError.Structure` |
| `118800012345` | `LibyaAlRaqmAlWataniError.Structure` |
| `220050012345` | `null` |
| `§19800012345` | `LibyaAlRaqmAlWataniError.Characters` |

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
2. the code in `src/PublicProjects.LibyaAlRaqmAlWatani/LibyaAlRaqmAlWatani.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` component documentation.
