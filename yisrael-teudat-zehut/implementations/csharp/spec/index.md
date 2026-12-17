# Spec: Israeli Identity Number (Israel) — C#

- **Package**: `PublicProjects.YisraelTeudatZehut`
- **Source**: [`src/PublicProjects.YisraelTeudatZehut/YisraelTeudatZehut.cs`](../src/PublicProjects.YisraelTeudatZehut/YisraelTeudatZehut.cs)
- **Status**: implemented
- **Twin**: the Rust crate `yisrael-teudat-zehut`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `yisrael-teudat-zehut` components and validator; [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)) |
| ISO 3166 code | `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes |

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

Where a person finds it: Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Normalization

### `YisraelTeudatZehut.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `000000018` | `000000018` |

## Contract

### `YisraelTeudatZehut.Validate(string value) : YisraelTeudatZehutError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.
- The rules are tried in this order and the first broken is returned:

1. `YisraelTeudatZehutError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `YisraelTeudatZehutError.Length`: too few or too many characters once separators are removed.
3. `YisraelTeudatZehutError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `YisraelTeudatZehutError.K`).

- `YisraelTeudatZehut.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `YisraelTeudatZehut.Parse(x)` throws `YisraelTeudatZehutException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `YisraelTeudatZehut.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `YisraelTeudatZehutError.Characters` | `characters that cannot appear in this identifier` | yes |
| `YisraelTeudatZehutError.Length` | `the wrong number of characters` | yes |
| `YisraelTeudatZehutError.Checksum` | `the check digit or check letter does not match` | yes |
| `YisraelTeudatZehutError.Date` | `an embedded date that is not a real calendar date` | no |
| `YisraelTeudatZehutError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `000000018` | `null` |
| `123456782` | `null` |
| `123456783` | `YisraelTeudatZehutError.Checksum` |
| `18` | `YisraelTeudatZehutError.Length` |
| `12345678x` | `YisraelTeudatZehutError.Characters` |
| `000000019` | `YisraelTeudatZehutError.Checksum` |
| `§00000018` | `YisraelTeudatZehutError.Characters` |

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
2. the code in `src/PublicProjects.YisraelTeudatZehut/YisraelTeudatZehut.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` component documentation.
