# Spec: Taxpayer Identification Number (VOEN) (Azerbaijan) — C#

- **Package**: `PublicProjects.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi`
- **Source**: [`src/PublicProjects.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi/AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.cs`](../src/PublicProjects.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi/AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.cs)
- **Status**: implemented
- **Twin**: the Rust crate `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Azerbaijan (Azərbaycan) |
| ISO 3166 code | `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Check digit | none published |

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

Where a person finds it: Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

## Format

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

## Normalization

### `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1400057421` | `1400057421` |

## Contract

### `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate(string value) : AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person.
- The rules are tried in this order and the first broken is returned:

1. `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length`: too few or too many characters once separators are removed.
3. `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.K`).

- `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Parse(x)` throws `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters` | `characters that cannot appear in this identifier` | yes |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length` | `the wrong number of characters` | yes |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Checksum` | `the check digit or check letter does not match` | no |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Date` | `an embedded date that is not a real calendar date` | no |
| `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1400057421` | `null` |
| `140005742` | `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length` |
| `1400057423` | `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure` |
| `1525855852` | `null` |
| `§400057421` | `AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters` |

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
2. the code in `src/PublicProjects.AzerbaycanVergiOdeyicisininEynilesdirmeNomresi/AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-input` and `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-view` component documentation.
