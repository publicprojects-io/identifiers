# Spec: Ayushman Bharat Health Account (ABHA) Number (India) — C#

- **Package**: `PublicProjects.BharatAyushmanBharatHealthAccountNumber`
- **Source**: [`src/PublicProjects.BharatAyushmanBharatHealthAccountNumber/BharatAyushmanBharatHealthAccountNumber.cs`](../src/PublicProjects.BharatAyushmanBharatHealthAccountNumber/BharatAyushmanBharatHealthAccountNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-ayushman-bharat-health-account-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-ayushman-bharat-health-account-number` components and validator; [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published |

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

Where a person finds it: Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Normalization

### `BharatAyushmanBharatHealthAccountNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `12-3456-7890-1234` | `12345678901234` |

## Contract

### `BharatAyushmanBharatHealthAccountNumber.Validate(string value) : BharatAyushmanBharatHealthAccountNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).
- The rules are tried in this order and the first broken is returned:

1. `BharatAyushmanBharatHealthAccountNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BharatAyushmanBharatHealthAccountNumberError.Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `BharatAyushmanBharatHealthAccountNumberError.K`).

- `BharatAyushmanBharatHealthAccountNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `BharatAyushmanBharatHealthAccountNumber.Parse(x)` throws `BharatAyushmanBharatHealthAccountNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `BharatAyushmanBharatHealthAccountNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BharatAyushmanBharatHealthAccountNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `BharatAyushmanBharatHealthAccountNumberError.Length` | `the wrong number of characters` | yes |
| `BharatAyushmanBharatHealthAccountNumberError.Checksum` | `the check digit or check letter does not match` | no |
| `BharatAyushmanBharatHealthAccountNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `BharatAyushmanBharatHealthAccountNumberError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `null` |
| `1234567890123` | `BharatAyushmanBharatHealthAccountNumberError.Length` |
| `§2-3456-7890-1234` | `BharatAyushmanBharatHealthAccountNumberError.Characters` |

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
2. the code in `src/PublicProjects.BharatAyushmanBharatHealthAccountNumber/BharatAyushmanBharatHealthAccountNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` component documentation.
