# Spec: Citizen Service Number (BSN) (Netherlands) — C

- **Package**: `nederland-burgerservice-nummer-with-c`
- **Source**: [`src/nederland_burgerservice_nummer.c`](../src/nederland_burgerservice_nummer.c)
- **Status**: implemented
- **Twin**: the Rust crate `nederland-burgerservice-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nederland-burgerservice-nummer` components and validator; [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t nederland_burgerservice_nummer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `111222333` | `111222333` |

## Contract

### `nederland_burgerservice_nummer_result nederland_burgerservice_nummer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits satisfying the 11-proof (weights 9 to 2 and then -1), and not all zeros.
- The rules are tried in this order and the first broken is returned:

1. `NEDERLAND_BURGERSERVICE_NUMMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NEDERLAND_BURGERSERVICE_NUMMER_LENGTH`: too few or too many characters once separators are removed.
3. `NEDERLAND_BURGERSERVICE_NUMMER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `NEDERLAND_BURGERSERVICE_NUMMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `NEDERLAND_BURGERSERVICE_NUMMER_OK`, `Err(Error::K)` ↔ `NEDERLAND_BURGERSERVICE_NUMMER_K`).

- `nederland_burgerservice_nummer_validate` returns `NEDERLAND_BURGERSERVICE_NUMMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `NEDERLAND_BURGERSERVICE_NUMMER_CHARACTERS`.
- `nederland_burgerservice_nummer_is_valid(x)` is true exactly when `nederland_burgerservice_nummer_validate(x)` is `NEDERLAND_BURGERSERVICE_NUMMER_OK`.
- `nederland_burgerservice_nummer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `nederland_burgerservice_nummer_parse(x, &v)` returns what `nederland_burgerservice_nummer_validate(x)` returns; on `NEDERLAND_BURGERSERVICE_NUMMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `nederland_burgerservice_nummer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NEDERLAND_BURGERSERVICE_NUMMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `NEDERLAND_BURGERSERVICE_NUMMER_LENGTH` | `the wrong number of characters` | yes |
| `NEDERLAND_BURGERSERVICE_NUMMER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `NEDERLAND_BURGERSERVICE_NUMMER_DATE` | `an embedded date that is not a real calendar date` | no |
| `NEDERLAND_BURGERSERVICE_NUMMER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `111222333` | `NEDERLAND_BURGERSERVICE_NUMMER_OK` |
| `111222334` | `NEDERLAND_BURGERSERVICE_NUMMER_CHECKSUM` |
| `000000000` | `NEDERLAND_BURGERSERVICE_NUMMER_CHECKSUM` |
| `11122233` | `NEDERLAND_BURGERSERVICE_NUMMER_LENGTH` |
| `11122233a` | `NEDERLAND_BURGERSERVICE_NUMMER_CHARACTERS` |
| `§11222333` | `NEDERLAND_BURGERSERVICE_NUMMER_CHARACTERS` |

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
2. the code in `src/nederland_burgerservice_nummer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Burgerservicenummer](https://en.wikipedia.org/wiki/Burgerservicenummer)
- Lily Design System `nederland-burgerservice-nummer-input` and `nederland-burgerservice-nummer-view` component documentation.
