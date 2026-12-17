# Spec: National Health Service (NHS) Number (United Kingdom) — C

- **Package**: `united-kingdom-national-health-service-number-with-c`
- **Source**: [`src/united_kingdom_national_health_service_number.c`](../src/united_kingdom_national_health_service_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `united-kingdom-national-health-service-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `united-kingdom-national-health-service-number` components and validator; [NHS number](https://en.wikipedia.org/wiki/NHS_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t united_kingdom_national_health_service_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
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

### `united_kingdom_national_health_service_number_result united_kingdom_national_health_service_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.
- The rules are tried in this order and the first broken is returned:

1. `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK`, `Err(Error::K)` ↔ `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_K`).

- `united_kingdom_national_health_service_number_validate` returns `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHARACTERS`.
- `united_kingdom_national_health_service_number_is_valid(x)` is true exactly when `united_kingdom_national_health_service_number_validate(x)` is `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK`.
- `united_kingdom_national_health_service_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `united_kingdom_national_health_service_number_parse(x, &v)` returns what `united_kingdom_national_health_service_number_validate(x)` returns; on `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `united_kingdom_national_health_service_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `943 476 5919` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` |
| `9434765919` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` |
| `943 476 5900` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` |
| `999 999 9999` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` |
| `943 476 5918` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHECKSUM` |
| `943 476 5960` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHECKSUM` |
| `943 476 591` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_LENGTH` |
| `943 476 59190` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_LENGTH` |
| `943 476 591X` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHARACTERS` |
| (empty string) | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHARACTERS` |
| `9434765080` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_OK` |
| `9434765030` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHECKSUM` |
| `9434765918` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHECKSUM` |
| `§43 476 5919` | `UNITED_KINGDOM_NATIONAL_HEALTH_SERVICE_NUMBER_CHARACTERS` |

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
2. the code in `src/united_kingdom_national_health_service_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [NHS number](https://en.wikipedia.org/wiki/NHS_number)
- Lily Design System `united-kingdom-national-health-service-number-input` and `united-kingdom-national-health-service-number-view` component documentation.
