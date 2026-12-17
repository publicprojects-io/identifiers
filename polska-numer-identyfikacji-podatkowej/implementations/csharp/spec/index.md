# Spec: Tax Identification Number (NIP) (Poland) — C#

- **Package**: `PublicProjects.PolskaNumerIdentyfikacjiPodatkowej`
- **Source**: [`src/PublicProjects.PolskaNumerIdentyfikacjiPodatkowej/PolskaNumerIdentyfikacjiPodatkowej.cs`](../src/PublicProjects.PolskaNumerIdentyfikacjiPodatkowej/PolskaNumerIdentyfikacjiPodatkowej.cs)
- **Status**: implemented
- **Twin**: the Rust crate `polska-numer-identyfikacji-podatkowej`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `polska-numer-identyfikacji-podatkowej` components and validator; [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Poland (Polska) |
| ISO 3166 code | `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes |

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

Where a person finds it: NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

## Format

10 numeric digits used for tax identification.

## Normalization

### `PolskaNumerIdentyfikacjiPodatkowej.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `123-456-32-18` | `1234563218` |
| `526-025-02-74` | `5260250274` |
| `526-025-02` | `52602502` |

## Contract

### `PolskaNumerIdentyfikacjiPodatkowej.Validate(string value) : PolskaNumerIdentyfikacjiPodatkowejError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `PolskaNumerIdentyfikacjiPodatkowejError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PolskaNumerIdentyfikacjiPodatkowejError.Length`: too few or too many characters once separators are removed.
3. `PolskaNumerIdentyfikacjiPodatkowejError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `PolskaNumerIdentyfikacjiPodatkowejError.K`).

- `PolskaNumerIdentyfikacjiPodatkowej.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `PolskaNumerIdentyfikacjiPodatkowej.Parse(x)` throws `PolskaNumerIdentyfikacjiPodatkowejException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `PolskaNumerIdentyfikacjiPodatkowej.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PolskaNumerIdentyfikacjiPodatkowejError.Characters` | `characters that cannot appear in this identifier` | yes |
| `PolskaNumerIdentyfikacjiPodatkowejError.Length` | `the wrong number of characters` | yes |
| `PolskaNumerIdentyfikacjiPodatkowejError.Checksum` | `the check digit or check letter does not match` | yes |
| `PolskaNumerIdentyfikacjiPodatkowejError.Date` | `an embedded date that is not a real calendar date` | no |
| `PolskaNumerIdentyfikacjiPodatkowejError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123-456-32-18` | `null` |
| `526-025-02-74` | `null` |
| `526-025-02` | `PolskaNumerIdentyfikacjiPodatkowejError.Length` |
| `0234563218` | `PolskaNumerIdentyfikacjiPodatkowejError.Checksum` |
| `§23-456-32-18` | `PolskaNumerIdentyfikacjiPodatkowejError.Characters` |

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
2. the code in `src/PublicProjects.PolskaNumerIdentyfikacjiPodatkowej/PolskaNumerIdentyfikacjiPodatkowej.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` component documentation.
