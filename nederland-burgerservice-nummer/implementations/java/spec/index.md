# Spec: Citizen Service Number (BSN) (Netherlands) — Java

- **Package**: `io.publicprojects:nederland-burgerservice-nummer-with-java`
- **Source**: [`src/main/java/io/publicprojects/nederland_burgerservice_nummer/NederlandBurgerserviceNummer.java`](../src/main/java/io/publicprojects/nederland_burgerservice_nummer/NederlandBurgerserviceNummer.java)
- **Status**: implemented
- **Twin**: the Rust crate `nederland-burgerservice-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nederland-burgerservice-nummer` components and validator; [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Netherlands (Nederland) |
| ISO 3166 code | `NL` |
| Identifier | Citizen Service Number (BSN) |
| Native name | Burgerservicenummer (BSN) |
| Check digit | yes |

Nine-digit citizen service number issued through the Personal Records Database (Basisregistratie Personen, BRP); introduced in 2007, validated with a variant of the eleven-test (Luhn-style) algorithm, and required for all dealings with the Dutch government.

Where a person finds it: Dutch passport, identity card (Nederlandse identiteitskaart), driving licence, payslips, tax correspondence, and the DigiD-protected MijnOverheid portal.

## Format

9-digit number issued via the Personal Records Database (BRP); validated with a variant of the eleven-test (Luhn) algorithm.

## Normalization

### `NederlandBurgerserviceNummer.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `111222333` | `111222333` |

## Contract

### `NederlandBurgerserviceNummer.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `Optional.empty()` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `Optional.empty()`, `Err(Error::K)` ↔ `Optional.of(ErrorKind.K)`).

- `NederlandBurgerserviceNummer.isValid(x)` is true exactly when `validate(x)` is empty.
- `NederlandBurgerserviceNummer.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `NederlandBurgerserviceNummer.tryParse(x)` is empty exactly when `parse` would throw.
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
| `111222333` | `Optional.empty()` |
| `111222334` | `Optional.of(ErrorKind.CHECKSUM)` |
| `000000000` | `Optional.of(ErrorKind.CHECKSUM)` |
| `11122233` | `Optional.of(ErrorKind.LENGTH)` |
| `11122233a` | `Optional.of(ErrorKind.CHARACTERS)` |
| `§11222333` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/nederland_burgerservice_nummer/NederlandBurgerserviceNummer.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` component documentation.
