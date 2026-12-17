# Spec: Personal Numerical Code (CNP) (Romania) — Java

- **Package**: `io.publicprojects:romania-cod-numeric-personal-with-java`
- **Source**: [`src/main/java/io/publicprojects/romania_cod_numeric_personal/RomaniaCodNumericPersonal.java`](../src/main/java/io/publicprojects/romania_cod_numeric_personal/RomaniaCodNumericPersonal.java)
- **Status**: implemented
- **Twin**: the Rust crate `romania-cod-numeric-personal`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `romania-cod-numeric-personal` components and validator; [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Romania (România) |
| ISO 3166 code | `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes |

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

Where a person finds it: Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Normalization

### `RomaniaCodNumericPersonal.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `1800101221144` | `1800101221144` |

## Contract

### `RomaniaCodNumericPersonal.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.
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

- `RomaniaCodNumericPersonal.isValid(x)` is true exactly when `validate(x)` is empty.
- `RomaniaCodNumericPersonal.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `RomaniaCodNumericPersonal.tryParse(x)` is empty exactly when `parse` would throw.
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
| `1800101221144` | `Optional.empty()` |
| `1800101221145` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1800101991144` | `Optional.of(ErrorKind.STRUCTURE)` |
| `1800231221144` | `Optional.of(ErrorKind.DATE)` |
| `180010122114` | `Optional.of(ErrorKind.LENGTH)` |
| `180010122114x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `5000229510010` | `Optional.empty()` |
| `7990229010012` | `Optional.empty()` |
| `1800101010041` | `Optional.empty()` |
| `0800101221144` | `Optional.of(ErrorKind.STRUCTURE)` |
| `1800101471144` | `Optional.of(ErrorKind.STRUCTURE)` |
| `3000229010010` | `Optional.of(ErrorKind.DATE)` |
| `§800101221144` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/romania_cod_numeric_personal/RomaniaCodNumericPersonal.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` component documentation.
