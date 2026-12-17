# Spec: Unique Labour Identification Code (CUIL) (Argentina) — Java

- **Package**: `io.publicprojects:argentina-codigo-unico-de-identificacion-laboral-with-java`
- **Source**: [`src/main/java/io/publicprojects/argentina_codigo_unico_de_identificacion_laboral/ArgentinaCodigoUnicoDeIdentificacionLaboral.java`](../src/main/java/io/publicprojects/argentina_codigo_unico_de_identificacion_laboral/ArgentinaCodigoUnicoDeIdentificacionLaboral.java)
- **Status**: implemented
- **Twin**: the Rust crate `argentina-codigo-unico-de-identificacion-laboral`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `argentina-codigo-unico-de-identificacion-laboral` components and validator; [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Argentina |
| ISO 3166 code | `AR` |
| Identifier | Unique Labour Identification Code (CUIL) |
| Native name | Código Único de Identificación Laboral (CUIL) |
| Check digit | yes |

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

Where a person finds it: Printed on the CUIL confirmation letter issued by ANSES, and required to register with an obra social (health-insurance fund) and for all employment and pension records.

## Format

Displayed as XX-NNNNNNNN-X: a two-digit prefix denoting registration type/sex (historically 20 male, 27 female, though this classification was discontinued in 2012), the eight-digit DNI (national identity document) number, and a Modulus-11 check digit computed over the ten preceding digits.

## Normalization

### `ArgentinaCodigoUnicoDeIdentificacionLaboral.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `20-12345678-6` | `20123456786` |

## Contract

### `ArgentinaCodigoUnicoDeIdentificacionLaboral.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits: a type prefix (20, 23, 24, 27, 30, 33, 34), the eight-digit DNI, and a check from weights 5 4 3 2 7 6 5 4 3 2, 11 minus the sum modulo 11 (11 is 0; 10 is never issued).
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `ArgentinaCodigoUnicoDeIdentificacionLaboral.isValid(x)` is true exactly when `validate(x)` is empty.
- `ArgentinaCodigoUnicoDeIdentificacionLaboral.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `ArgentinaCodigoUnicoDeIdentificacionLaboral.tryParse(x)` is empty exactly when `parse` would throw.
- `value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `20-12345678-6` | `Optional.empty()` |
| `2012345678` | `Optional.of(ErrorKind.LENGTH)` |
| `00123456786` | `Optional.of(ErrorKind.STRUCTURE)` |
| `30123456786` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§0-12345678-6` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/argentina_codigo_unico_de_identificacion_laboral/ArgentinaCodigoUnicoDeIdentificacionLaboral.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [Código Único de Identificación Laboral](https://en.wikipedia.org/wiki/C%C3%B3digo_%C3%9Anico_de_Identificaci%C3%B3n_Laboral)
- Lily Design System `argentina-codigo-unico-de-identificacion-laboral-input` and `argentina-codigo-unico-de-identificacion-laboral-view` component documentation.
