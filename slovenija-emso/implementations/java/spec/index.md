# Spec: Unique Master Citizen Number (EMŠO) (Slovenia) — Java

- **Package**: `io.publicprojects:slovenija-emso-with-java`
- **Source**: [`src/main/java/io/publicprojects/slovenija_emso/SlovenijaEmso.java`](../src/main/java/io/publicprojects/slovenija_emso/SlovenijaEmso.java)
- **Status**: implemented
- **Twin**: the Rust crate `slovenija-emso`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `slovenija-emso` components and validator; [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Slovenia (Slovenija) |
| ISO 3166 code | `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes |

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

Where a person finds it: Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Normalization

### `SlovenijaEmso.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `0101006500006` | `0101006500006` |

## Contract

### `SlovenijaEmso.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.DATE`: the embedded date of birth is not a real calendar date.
4. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `SlovenijaEmso.isValid(x)` is true exactly when `validate(x)` is empty.
- `SlovenijaEmso.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `SlovenijaEmso.tryParse(x)` is empty exactly when `parse` would throw.
- `value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | yes |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `0101006500006` | `Optional.empty()` |
| `0101006500007` | `Optional.of(ErrorKind.CHECKSUM)` |
| `3102006500006` | `Optional.of(ErrorKind.DATE)` |
| `010100650000` | `Optional.of(ErrorKind.LENGTH)` |
| `010100650000x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `2902000500004` | `Optional.empty()` |
| `0101006500030` | `Optional.empty()` |
| `0101006500090` | `Optional.of(ErrorKind.CHECKSUM)` |
| `2902900500004` | `Optional.of(ErrorKind.DATE)` |
| `§101006500006` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/slovenija_emso/SlovenijaEmso.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` component documentation.
