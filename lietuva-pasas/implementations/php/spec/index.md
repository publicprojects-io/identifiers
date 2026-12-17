# Spec: Lithuanian Passport Number (Lithuania) — PHP

- **Package**: `publicprojects/lietuva-pasas-with-php`
- **Source**: [`src/LietuvaPasas.php`](../src/LietuvaPasas.php)
- **Status**: implemented
- **Twin**: the Rust crate `lietuva-pasas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `lietuva-pasas` components and validator; [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)

This file is the contract for the package and the source of truth. Where the code, the
PHPDoc, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `LietuvaPasas::compact(string $value): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never throws.
- Idempotent: `compact(compact($x)) === compact($x)`.

| Input | `compact` |
|---|---|
| `12345678` | `12345678` |

## Contract

### `LietuvaPasas::validate(string $value): ?ErrorKind`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, for a passport or an identity card. No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind::Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind::Length`: too few or too many characters once separators are removed.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ErrorKind::K`).

- `LietuvaPasas::isValid($x)` is true exactly when `validate($x)` is `null`.
- `LietuvaPasas::parse($x)` throws `IdentifierException` with `kind() === $e` exactly when `validate($x)` is `$e`; otherwise it holds `compact($x)`.
- `LietuvaPasas::tryParse($x)` is `null` exactly when `parse` would throw.
- `value()`, `__toString()` and `jsonSerialize()` give the compact form; `equals` compares it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind::Characters` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind::Length` | `the wrong number of characters` | yes |
| `ErrorKind::Checksum` | `the check digit or check letter does not match` | no |
| `ErrorKind::Date` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind::Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `12345678` | `null` |
| `1234567` | `ErrorKind::Length` |
| `§2345678` | `ErrorKind::Characters` |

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
2. the code in `src/LietuvaPasas.php`, and the Rust twin's;
3. the PHPDoc and the README;
4. the tests, including the worked examples table above.

## References

- [Lithuanian passport](https://en.wikipedia.org/wiki/Lithuanian_passport)
- Lily Design System `lietuva-pasas-input` and `lietuva-pasas-view` component documentation.
