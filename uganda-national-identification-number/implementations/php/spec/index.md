# Spec: National Identification Number (NIN) (Uganda) — PHP

- **Package**: `publicprojects/uganda-national-identification-number-with-php`
- **Source**: [`src/UgandaNationalIdentificationNumber.php`](../src/UgandaNationalIdentificationNumber.php)
- **Status**: implemented
- **Twin**: the Rust crate `uganda-national-identification-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `uganda-national-identification-number` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
PHPDoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Uganda |
| ISO 3166 code | `UG` |
| Identifier | National Identification Number (NIN) |
| Native name | National Identification Number (NIN) |
| Check digit | none published |

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

Where a person finds it: Printed on the Ugandan national identity card, and asked for to register a SIM card, open a bank account or access public services.

## Format

Fourteen characters issued by the National Identification and Registration Authority (NIRA): two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.

## Normalization

### `UgandaNationalIdentificationNumber::compact(string $value): string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never throws.
- Idempotent: `compact(compact($x)) === compact($x)`.

| Input | `compact` |
|---|---|
| `CM90123456ABCD` | `CM90123456ABCD` |

## Contract

### `UgandaNationalIdentificationNumber::validate(string $value): ?ErrorKind`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Fourteen characters issued by the National Identification and Registration Authority: two letters (such as CM or CF, citizen male or female), eight digits beginning with the last two digits of the year of birth, and four letters or digits. No check algorithm is published.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind::Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind::Length`: too few or too many characters once separators are removed.
3. `ErrorKind::Structure`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ErrorKind::K`).

- `UgandaNationalIdentificationNumber::isValid($x)` is true exactly when `validate($x)` is `null`.
- `UgandaNationalIdentificationNumber::parse($x)` throws `IdentifierException` with `kind() === $e` exactly when `validate($x)` is `$e`; otherwise it holds `compact($x)`.
- `UgandaNationalIdentificationNumber::tryParse($x)` is `null` exactly when `parse` would throw.
- `value()`, `__toString()` and `jsonSerialize()` give the compact form; `equals` compares it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind::Characters` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind::Length` | `the wrong number of characters` | yes |
| `ErrorKind::Checksum` | `the check digit or check letter does not match` | no |
| `ErrorKind::Date` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind::Structure` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `CM90123456ABCD` | `null` |
| `CM90123456ABC` | `ErrorKind::Length` |
| `C190123456ABCD` | `ErrorKind::Structure` |
| `CM9012345AABCD` | `ErrorKind::Structure` |
| `CF85012345678X` | `null` |
| `§M90123456ABCD` | `ErrorKind::Characters` |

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
2. the code in `src/UgandaNationalIdentificationNumber.php`, and the Rust twin's;
3. the PHPDoc and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `uganda-national-identification-number-input` and `uganda-national-identification-number-view` component documentation.
