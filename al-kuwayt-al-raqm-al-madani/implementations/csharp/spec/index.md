# Spec: Civil ID Number (Kuwait) — C#

- **Package**: `PublicProjects.AlKuwaytAlRaqmAlMadani`
- **Source**: [`src/PublicProjects.AlKuwaytAlRaqmAlMadani/AlKuwaytAlRaqmAlMadani.cs`](../src/PublicProjects.AlKuwaytAlRaqmAlMadani/AlKuwaytAlRaqmAlMadani.cs)
- **Status**: implemented
- **Twin**: the Rust crate `al-kuwayt-al-raqm-al-madani`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `al-kuwayt-al-raqm-al-madani` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)) |
| ISO 3166 code | `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes |

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

Where a person finds it: Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Normalization

### `AlKuwaytAlRaqmAlMadani.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `290011501239` | `290011501239` |

## Contract

### `AlKuwaytAlRaqmAlMadani.Validate(string value) : AlKuwaytAlRaqmAlMadaniError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.
- The rules are tried in this order and the first broken is returned:

1. `AlKuwaytAlRaqmAlMadaniError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `AlKuwaytAlRaqmAlMadaniError.Length`: too few or too many characters once separators are removed.
3. `AlKuwaytAlRaqmAlMadaniError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `AlKuwaytAlRaqmAlMadaniError.Date`: the embedded date of birth is not a real calendar date.
5. `AlKuwaytAlRaqmAlMadaniError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `AlKuwaytAlRaqmAlMadaniError.K`).

- `AlKuwaytAlRaqmAlMadani.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `AlKuwaytAlRaqmAlMadani.Parse(x)` throws `AlKuwaytAlRaqmAlMadaniException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `AlKuwaytAlRaqmAlMadani.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `AlKuwaytAlRaqmAlMadaniError.Characters` | `characters that cannot appear in this identifier` | yes |
| `AlKuwaytAlRaqmAlMadaniError.Length` | `the wrong number of characters` | yes |
| `AlKuwaytAlRaqmAlMadaniError.Checksum` | `the check digit or check letter does not match` | yes |
| `AlKuwaytAlRaqmAlMadaniError.Date` | `an embedded date that is not a real calendar date` | yes |
| `AlKuwaytAlRaqmAlMadaniError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `290011501239` | `null` |
| `29001150123` | `AlKuwaytAlRaqmAlMadaniError.Length` |
| `190011501239` | `AlKuwaytAlRaqmAlMadaniError.Structure` |
| `290013501239` | `AlKuwaytAlRaqmAlMadaniError.Date` |
| `290011501238` | `AlKuwaytAlRaqmAlMadaniError.Checksum` |
| `290011501247` | `null` |
| `000000000027` | `AlKuwaytAlRaqmAlMadaniError.Structure` |
| `§90011501239` | `AlKuwaytAlRaqmAlMadaniError.Characters` |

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
2. the code in `src/PublicProjects.AlKuwaytAlRaqmAlMadani/AlKuwaytAlRaqmAlMadani.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` component documentation.
