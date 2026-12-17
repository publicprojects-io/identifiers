# Spec: Lithuanian Passport Number (Lithuania) — C#

- **Package**: `PublicProjects.LietuvaPasas`
- **Source**: [`src/PublicProjects.LietuvaPasas/LietuvaPasas.cs`](../src/PublicProjects.LietuvaPasas/LietuvaPasas.cs)
- **Status**: implemented
- **Twin**: the Rust crate `lietuva-pasas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `lietuva-pasas` components and validator; [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Lithuania (Lietuva) |
| ISO 3166 code | `LT` |
| Identifier | Lithuanian Passport Number |
| Native name | Pasas |
| Check digit | none published |

Eight-digit passport-document number printed on the Lithuanian passport (the same document number form is also used on the national ID card).

Where a person finds it: Lithuanian passport (Pasas) and national ID card issued by the Migration Department.

## Format

8-digit passport or identity card number.

## Normalization

### `LietuvaPasas.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `LietuvaPasas.Validate(string value) : LietuvaPasasError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, for a passport or an identity card. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `LietuvaPasasError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LietuvaPasasError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `LietuvaPasasError.K`).

- `LietuvaPasas.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `LietuvaPasas.Parse(x)` throws `LietuvaPasasException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `LietuvaPasas.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LietuvaPasasError.Characters` | `characters that cannot appear in this identifier` | yes |
| `LietuvaPasasError.Length` | `the wrong number of characters` | yes |
| `LietuvaPasasError.Checksum` | `the check digit or check letter does not match` | no |
| `LietuvaPasasError.Date` | `an embedded date that is not a real calendar date` | no |
| `LietuvaPasasError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678` | `null` |
| `1234567` | `LietuvaPasasError.Length` |
| `§2345678` | `LietuvaPasasError.Characters` |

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
2. the code in `src/PublicProjects.LietuvaPasas/LietuvaPasas.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)
- Lily Design System `lietuva-pasas-input` and `lietuva-pasas-view` component documentation.
