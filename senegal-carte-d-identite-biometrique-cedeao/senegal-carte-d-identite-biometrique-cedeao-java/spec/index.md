# Spec: ECOWAS Biometric Identity Card Number (Senegal) — Java

- **Package**: `io.publicprojects:senegal-carte-d-identite-biometrique-cedeao-with-java`
- **Source**: [`src/main/java/io/publicprojects/senegal_carte_d_identite_biometrique_cedeao/SenegalCarteDIdentiteBiometriqueCedeao.java`](../src/main/java/io/publicprojects/senegal_carte_d_identite_biometrique_cedeao/SenegalCarteDIdentiteBiometriqueCedeao.java)
- **Status**: implemented
- **Twin**: the Rust crate `senegal-carte-d-identite-biometrique-cedeao`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `senegal-carte-d-identite-biometrique-cedeao` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Senegal (Sénégal) |
| ISO 3166 code | `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published |

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

Where a person finds it: Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Normalization

### `SenegalCarteDIdentiteBiometriqueCedeao.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `1 01 19800115 12345 6` | `10119800115123456` |

## Contract

### `SenegalCarteDIdentiteBiometriqueCedeao.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `ErrorKind.DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `SenegalCarteDIdentiteBiometriqueCedeao.isValid(x)` is true exactly when `validate(x)` is empty.
- `SenegalCarteDIdentiteBiometriqueCedeao.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `SenegalCarteDIdentiteBiometriqueCedeao.tryParse(x)` is empty exactly when `parse` would throw.
- `value()` and `toString()` give the compact form; `equals`, `hashCode` and `compareTo` use it.
- The constructor is private.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | no |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | yes |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `Optional.empty()` |
| `1011980011512345` | `Optional.of(ErrorKind.LENGTH)` |
| `30119800115123456` | `Optional.of(ErrorKind.STRUCTURE)` |
| `10119800230123456` | `Optional.of(ErrorKind.DATE)` |
| `21420000229000011` | `Optional.empty()` |
| `§ 01 19800115 12345 6` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/senegal_carte_d_identite_biometrique_cedeao/SenegalCarteDIdentiteBiometriqueCedeao.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` component documentation.
