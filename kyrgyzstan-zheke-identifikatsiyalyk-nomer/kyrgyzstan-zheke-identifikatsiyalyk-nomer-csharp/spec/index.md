# Spec: Personal Identification Number (PIN) (Kyrgyzstan) — C#

- **Package**: `PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer`
- **Source**: [`src/PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer/KyrgyzstanZhekeIdentifikatsiyalykNomer.cs`](../src/PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer/KyrgyzstanZhekeIdentifikatsiyalykNomer.cs)
- **Status**: implemented
- **Twin**: the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)) |
| ISO 3166 code | `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Check digit | none published |

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

Where a person finds it: Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Normalization

### `KyrgyzstanZhekeIdentifikatsiyalykNomer.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `21501199010012` | `21501199010012` |

## Contract

### `KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate(string value) : KyrgyzstanZhekeIdentifikatsiyalykNomerError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.
- The rules are tried in this order and the first broken is returned:

1. `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length`: too few or too many characters once separators are removed.
3. `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `KyrgyzstanZhekeIdentifikatsiyalykNomerError.K`).

- `KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `KyrgyzstanZhekeIdentifikatsiyalykNomer.Parse(x)` throws `KyrgyzstanZhekeIdentifikatsiyalykNomerException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `KyrgyzstanZhekeIdentifikatsiyalykNomer.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters` | `characters that cannot appear in this identifier` | yes |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length` | `the wrong number of characters` | yes |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Checksum` | `the check digit or check letter does not match` | no |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date` | `an embedded date that is not a real calendar date` | yes |
| `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `21501199010012` | `null` |
| `2150119901001` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length` |
| `01501199010012` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure` |
| `23002199010012` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date` |
| `12902200050011` | `null` |
| `§1501199010012` | `KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters` |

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
2. the code in `src/PublicProjects.KyrgyzstanZhekeIdentifikatsiyalykNomer/KyrgyzstanZhekeIdentifikatsiyalykNomer.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` component documentation.
