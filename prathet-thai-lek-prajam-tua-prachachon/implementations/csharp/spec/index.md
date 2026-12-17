# Spec: National Identification Number (Thailand) — C#

- **Package**: `PublicProjects.PrathetThaiLekPrajamTuaPrachachon`
- **Source**: [`src/PublicProjects.PrathetThaiLekPrajamTuaPrachachon/PrathetThaiLekPrajamTuaPrachachon.cs`](../src/PublicProjects.PrathetThaiLekPrajamTuaPrachachon/PrathetThaiLekPrajamTuaPrachachon.cs)
- **Status**: implemented
- **Twin**: the Rust crate `prathet-thai-lek-prajam-tua-prachachon`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `prathet-thai-lek-prajam-tua-prachachon` components and validator; [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)) |
| ISO 3166 code | `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes |

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

Where a person finds it: Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Normalization

### `PrathetThaiLekPrajamTuaPrachachon.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `1-1017-00203-51-4` | `1101700203514` |
| `1-1017-00207-03-0` | `1101700207030` |
| `1-1017-00207-03` | `110170020703` |

## Contract

### `PrathetThaiLekPrajamTuaPrachachon.Validate(string value) : PrathetThaiLekPrajamTuaPrachachonError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `PrathetThaiLekPrajamTuaPrachachonError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `PrathetThaiLekPrajamTuaPrachachonError.Length`: too few or too many characters once separators are removed.
3. `PrathetThaiLekPrajamTuaPrachachonError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `PrathetThaiLekPrajamTuaPrachachonError.K`).

- `PrathetThaiLekPrajamTuaPrachachon.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `PrathetThaiLekPrajamTuaPrachachon.Parse(x)` throws `PrathetThaiLekPrajamTuaPrachachonException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `PrathetThaiLekPrajamTuaPrachachon.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `PrathetThaiLekPrajamTuaPrachachonError.Characters` | `characters that cannot appear in this identifier` | yes |
| `PrathetThaiLekPrajamTuaPrachachonError.Length` | `the wrong number of characters` | yes |
| `PrathetThaiLekPrajamTuaPrachachonError.Checksum` | `the check digit or check letter does not match` | yes |
| `PrathetThaiLekPrajamTuaPrachachonError.Date` | `an embedded date that is not a real calendar date` | no |
| `PrathetThaiLekPrajamTuaPrachachonError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1-1017-00203-51-4` | `null` |
| `1-1017-00207-03-0` | `null` |
| `1-1017-00207-03` | `PrathetThaiLekPrajamTuaPrachachonError.Length` |
| `0101700203514` | `PrathetThaiLekPrajamTuaPrachachonError.Checksum` |
| `§-1017-00203-51-4` | `PrathetThaiLekPrajamTuaPrachachonError.Characters` |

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
2. the code in `src/PublicProjects.PrathetThaiLekPrajamTuaPrachachon/PrathetThaiLekPrajamTuaPrachachon.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` component documentation.
