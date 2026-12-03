# Spec: Personal Code (Latvia) — Java

- **Package**: `io.publicprojects:latvija-personas-kods-with-java`
- **Source**: [`src/main/java/io/publicprojects/latvija_personas_kods/LatvijaPersonasKods.java`](../src/main/java/io/publicprojects/latvija_personas_kods/LatvijaPersonasKods.java)
- **Status**: implemented
- **Twin**: the Rust crate `latvija-personas-kods`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `latvija-personas-kods` components and validator; [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Latvia (Latvija) |
| ISO 3166 code | `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes |

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

Where a person finds it: Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Normalization

### `LatvijaPersonasKods.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `161175-19997` | `16117519997` |
| `161175-19998` | `16117519998` |
| `311175-19997` | `31117519997` |
| `161175-39997` | `16117539997` |
| `161175-1999` | `1611751999` |
| `161175-1999x` | `1611751999x` |
| `290200-20017` | `29020020017` |
| `290200-00017` | `29020000017` |

## Contract

### `LatvijaPersonasKods.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ErrorKind.DATE`: the embedded date of birth is not a real calendar date.
5. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `LatvijaPersonasKods.isValid(x)` is true exactly when `validate(x)` is empty.
- `LatvijaPersonasKods.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `LatvijaPersonasKods.tryParse(x)` is empty exactly when `parse` would throw.
- `value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | yes |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `161175-19997` | `Optional.empty()` |
| `32123456789` | `Optional.empty()` |
| `161175-19998` | `Optional.of(ErrorKind.CHECKSUM)` |
| `311175-19997` | `Optional.of(ErrorKind.DATE)` |
| `161175-39997` | `Optional.of(ErrorKind.STRUCTURE)` |
| `161175-1999` | `Optional.of(ErrorKind.LENGTH)` |
| `161175-1999x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `32009999999` | `Optional.empty()` |
| `290200-20017` | `Optional.empty()` |
| `290200-00017` | `Optional.of(ErrorKind.DATE)` |
| `§61175-19997` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/latvija_personas_kods/LatvijaPersonasKods.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` component documentation.
