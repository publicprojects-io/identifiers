# Spec: Unique Population Registry Code (CURP) (Mexico) — Java

- **Package**: `io.publicprojects:mexico-clave-unica-de-registro-de-poblacion-with-java`
- **Source**: [`src/main/java/io/publicprojects/mexico_clave_unica_de_registro_de_poblacion/MexicoClaveUnicaDeRegistroDePoblacion.java`](../src/main/java/io/publicprojects/mexico_clave_unica_de_registro_de_poblacion/MexicoClaveUnicaDeRegistroDePoblacion.java)
- **Status**: implemented
- **Twin**: the Rust crate `mexico-clave-unica-de-registro-de-poblacion`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `mexico-clave-unica-de-registro-de-poblacion` components and validator; [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Mexico (México) |
| ISO 3166 code | `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes |

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

Where a person finds it: Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Normalization

### `MexicoClaveUnicaDeRegistroDePoblacion.compact(String value) : String`

- The identifier as the validator reads it: separators removed (none; the value is taken exactly as given); nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `GODE561231HDFRRN00` | `GODE561231HDFRRN00` |

## Contract

### `MexicoClaveUnicaDeRegistroDePoblacion.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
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

- `MexicoClaveUnicaDeRegistroDePoblacion.isValid(x)` is true exactly when `validate(x)` is empty.
- `MexicoClaveUnicaDeRegistroDePoblacion.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `MexicoClaveUnicaDeRegistroDePoblacion.tryParse(x)` is empty exactly when `parse` would throw.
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
| `GODE561231HDFRRN00` | `Optional.empty()` |
| `HEGG560427MVZRRL04` | `Optional.empty()` |
| `GODE561231HDFRRN0` | `Optional.of(ErrorKind.LENGTH)` |
| `0ODE561231HDFRRN00` | `Optional.of(ErrorKind.STRUCTURE)` |
| `GODE560231HDFRRN00` | `Optional.of(ErrorKind.DATE)` |
| `AODE561231HDFRRN00` | `Optional.of(ErrorKind.CHECKSUM)` |
| `GODE560229XDFRRN04` | `Optional.empty()` |
| `GODE561231ÑDFRRN00` | `Optional.of(ErrorKind.STRUCTURE)` |
| `GODE561231ZDFRRN00` | `Optional.of(ErrorKind.STRUCTURE)` |
| `§ODE561231HDFRRN00` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/mexico_clave_unica_de_registro_de_poblacion/MexicoClaveUnicaDeRegistroDePoblacion.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` component documentation.
