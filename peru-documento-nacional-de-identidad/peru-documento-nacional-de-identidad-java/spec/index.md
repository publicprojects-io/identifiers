# Spec: National Identity Document (DNI) (Peru) — Java

- **Package**: `io.publicprojects:peru-documento-nacional-de-identidad-with-java`
- **Source**: [`src/main/java/io/publicprojects/peru_documento_nacional_de_identidad/PeruDocumentoNacionalDeIdentidad.java`](../src/main/java/io/publicprojects/peru_documento_nacional_de_identidad/PeruDocumentoNacionalDeIdentidad.java)
- **Status**: implemented
- **Twin**: the Rust crate `peru-documento-nacional-de-identidad`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `peru-documento-nacional-de-identidad` components and validator; [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Peru (Perú) |
| ISO 3166 code | `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes |

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

Where a person finds it: Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Normalization

### `PeruDocumentoNacionalDeIdentidad.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `10117410-2` | `101174102` |
| `10117410-G` | `10117410G` |
| `10117410-3` | `101174103` |

## Contract

### `PeruDocumentoNacionalDeIdentidad.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `PeruDocumentoNacionalDeIdentidad.isValid(x)` is true exactly when `validate(x)` is empty.
- `PeruDocumentoNacionalDeIdentidad.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `PeruDocumentoNacionalDeIdentidad.tryParse(x)` is empty exactly when `parse` would throw.
- `value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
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
| `10117410-2` | `Optional.empty()` |
| `10117410` | `Optional.empty()` |
| `10117410-G` | `Optional.empty()` |
| `10117410-3` | `Optional.of(ErrorKind.CHECKSUM)` |
| `1011741020` | `Optional.of(ErrorKind.LENGTH)` |
| `§0117410-2` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/peru_documento_nacional_de_identidad/PeruDocumentoNacionalDeIdentidad.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` component documentation.
