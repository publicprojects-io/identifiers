# Spec: National Health Service (NHS) Number (United Kingdom) — Kotlin

- **Package**: `io.publicprojects:united-kingdom-national-health-service-number-with-kotlin`
- **Source**: [`src/main/kotlin/io/publicprojects/united_kingdom_national_health_service_number/UnitedKingdomNationalHealthServiceNumber.kt`](../src/main/kotlin/io/publicprojects/united_kingdom_national_health_service_number/UnitedKingdomNationalHealthServiceNumber.kt)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-health-service-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-health-service-number` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
KDoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | United Kingdom |
| ISO 3166 code | `GB` |
| Identifier | National Health Service (NHS) Number |
| Native name | National Health Service (NHS) Number |
| Check digit | yes |

Shared NHS numbering scheme across England, Wales, and the Isle of Man: ten digits in 3-3-4 format with a Modulus-11 check digit. Scotland and Tuaisceart Eireann operate parallel schemes (CHI and H&C Number) using the same ten-digit shape.

Where a person finds it: NHS medical card, GP correspondence, prescriptions, hospital letters, and the NHS App.

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, shared across England, Wales, and the Isle of Man.

## Normalization

### `UnitedKingdomNationalHealthServiceNumber.compact(value: String): String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `943 476 5919` | `9434765919` |
| `943 476 5900` | `9434765900` |
| `999 999 9999` | `9999999999` |
| `943 476 5918` | `9434765918` |
| `943 476 5960` | `9434765960` |
| `943 476 591` | `943476591` |
| `943 476 59190` | `94347659190` |
| `943 476 591X` | `943476591X` |

## Contract

### `UnitedKingdomNationalHealthServiceNumber.validate(value: String): ErrorKind?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `ErrorKind.K`).

- `UnitedKingdomNationalHealthServiceNumber.isValid(x)` is true exactly when `validate(x)` is `null`.
- `UnitedKingdomNationalHealthServiceNumber.parse(x)` throws `IdentifierException` with `kind == e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `UnitedKingdomNationalHealthServiceNumber.parseOrNull(x)` is `null` exactly when `parse` would throw.
- `value` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `null` |
| `9434765919` | `null` |
| `943 476 5900` | `null` |
| `999 999 9999` | `null` |
| `943 476 5918` | `ErrorKind.CHECKSUM` |
| `943 476 5960` | `ErrorKind.CHECKSUM` |
| `943 476 591` | `ErrorKind.LENGTH` |
| `943 476 59190` | `ErrorKind.LENGTH` |
| `943 476 591X` | `ErrorKind.CHARACTERS` |
| (empty string) | `ErrorKind.CHARACTERS` |
| `9434765080` | `null` |
| `9434765030` | `ErrorKind.CHECKSUM` |
| `9434765918` | `ErrorKind.CHECKSUM` |
| `§43 476 5919` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/main/kotlin/io/publicprojects/united_kingdom_national_health_service_number/UnitedKingdomNationalHealthServiceNumber.kt`, and the Rust twin's;
3. the KDoc and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` component documentation.
