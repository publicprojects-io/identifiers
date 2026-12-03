# Spec: Personal Code (Lithuania) — C#

- **Package**: `PublicProjects.LietuvaAsmensKodas`
- **Source**: [`src/PublicProjects.LietuvaAsmensKodas/LietuvaAsmensKodas.cs`](../src/PublicProjects.LietuvaAsmensKodas/LietuvaAsmensKodas.cs)
- **Status**: implemented
- **Twin**: the Rust crate `lietuva-asmens-kodas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `lietuva-asmens-kodas` components and validator; [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Lithuania (Lietuva) |
| ISO 3166 code | `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes |

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

Where a person finds it: Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Normalization

### `LietuvaAsmensKodas.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `33309240064` | `33309240064` |

## Contract

### `LietuvaAsmensKodas.Validate(string value) : LietuvaAsmensKodasError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
- The rules are tried in this order and the first broken is returned:

1. `LietuvaAsmensKodasError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `LietuvaAsmensKodasError.Length`: too few or too many characters once separators are removed.
3. `LietuvaAsmensKodasError.Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `LietuvaAsmensKodasError.Date`: the embedded date of birth is not a real calendar date.
5. `LietuvaAsmensKodasError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `LietuvaAsmensKodasError.K`).

- `LietuvaAsmensKodas.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `LietuvaAsmensKodas.Parse(x)` throws `LietuvaAsmensKodasException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `LietuvaAsmensKodas.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `LietuvaAsmensKodasError.Characters` | `characters that cannot appear in this identifier` | yes |
| `LietuvaAsmensKodasError.Length` | `the wrong number of characters` | yes |
| `LietuvaAsmensKodasError.Checksum` | `the check digit or check letter does not match` | yes |
| `LietuvaAsmensKodasError.Date` | `an embedded date that is not a real calendar date` | yes |
| `LietuvaAsmensKodasError.Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `33309240064` | `null` |
| `39001010841` | `null` |
| `39001010590` | `null` |
| `3900101000` | `LietuvaAsmensKodasError.Length` |
| `3900101000x` | `LietuvaAsmensKodasError.Characters` |
| `03309240064` | `LietuvaAsmensKodasError.Structure` |
| `33319240064` | `LietuvaAsmensKodasError.Date` |
| `13309240064` | `LietuvaAsmensKodasError.Checksum` |
| `§3309240064` | `LietuvaAsmensKodasError.Characters` |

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
2. the code in `src/PublicProjects.LietuvaAsmensKodas/LietuvaAsmensKodas.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` component documentation.
