# Spec: Personal Code (Lithuania) — Java

- **Package**: `io.publicprojects:lietuva-asmens-kodas-with-java`
- **Source**: [`src/main/java/io/publicprojects/lietuva_asmens_kodas/LietuvaAsmensKodas.java`](../src/main/java/io/publicprojects/lietuva_asmens_kodas/LietuvaAsmensKodas.java)
- **Status**: implemented
- **Twin**: the Rust crate `lietuva-asmens-kodas`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `lietuva-asmens-kodas` components and validator; [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)

This file is the contract for the package and the source of truth. Where the code, the
Javadoc, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Lithuania (Lietuva) |
| ISO 3166 code | `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes |

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

Where a person finds it: Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Normalization

### `LietuvaAsmensKodas.compact(String value) : String`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `NullPointerException` only for null.
- Idempotent: `compact(compact(x)).equals(compact(x))`.

| Input | `compact` |
|---|---|
| `33309240064` | `33309240064` |

## Contract

### `LietuvaAsmensKodas.validate(String value) : Optional<ErrorKind>`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).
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

- `LietuvaAsmensKodas.isValid(x)` is true exactly when `validate(x)` is empty.
- `LietuvaAsmensKodas.parse(x)` throws `IdentifierException` with `kind() == e` exactly when `validate(x)` is `Optional.of(e)`; otherwise it holds `compact(x)`.
- `LietuvaAsmensKodas.tryParse(x)` is empty exactly when `parse` would throw.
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
| `33309240064` | `Optional.empty()` |
| `39001010841` | `Optional.empty()` |
| `39001010590` | `Optional.empty()` |
| `3900101000` | `Optional.of(ErrorKind.LENGTH)` |
| `3900101000x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `03309240064` | `Optional.of(ErrorKind.STRUCTURE)` |
| `33319240064` | `Optional.of(ErrorKind.DATE)` |
| `13309240064` | `Optional.of(ErrorKind.CHECKSUM)` |
| `§3309240064` | `Optional.of(ErrorKind.CHARACTERS)` |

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
2. the code in `src/main/java/io/publicprojects/lietuva_asmens_kodas/LietuvaAsmensKodas.java`, and the Rust twin's;
3. the Javadoc and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` component documentation.
