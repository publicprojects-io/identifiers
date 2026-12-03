# Spec: National Passport Number (Netherlands) — C

- **Package**: `nederland-paspoort-nummer-with-c`
- **Source**: [`src/nederland_paspoort_nummer.c`](../src/nederland_paspoort_nummer.c)
- **Status**: implemented
- **Twin**: the Rust crate `nederland-paspoort-nummer`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `nederland-paspoort-nummer` components and validator; [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Netherlands (Nederland) |
| ISO 3166 code | `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Check digit | none published |

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

Where a person finds it: Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

## Format

9 characters: positions 1-2 [A-Z] except 'O', positions 3-8 [A-Z 0-9] except 'O', position 9 [0-9].

## Normalization

### `size_t nederland_paspoort_nummer_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `SPECI2014` | `SPECI2014` |

## Contract

### `nederland_paspoort_nummer_result nederland_paspoort_nummer_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is never used (the digit 0 is). No check digit is published.
- The rules are tried in this order and the first broken is returned:

1. `NEDERLAND_PASPOORT_NUMMER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `NEDERLAND_PASPOORT_NUMMER_LENGTH`: too few or too many characters once separators are removed.
3. `NEDERLAND_PASPOORT_NUMMER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `NEDERLAND_PASPOORT_NUMMER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `NEDERLAND_PASPOORT_NUMMER_OK`, `Err(Error::K)` ↔ `NEDERLAND_PASPOORT_NUMMER_K`).

- `nederland_paspoort_nummer_validate` returns `NEDERLAND_PASPOORT_NUMMER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `NEDERLAND_PASPOORT_NUMMER_CHARACTERS`.
- `nederland_paspoort_nummer_is_valid(x)` is true exactly when `nederland_paspoort_nummer_validate(x)` is `NEDERLAND_PASPOORT_NUMMER_OK`.
- `nederland_paspoort_nummer_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `nederland_paspoort_nummer_parse(x, &v)` returns what `nederland_paspoort_nummer_validate(x)` returns; on `NEDERLAND_PASPOORT_NUMMER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `nederland_paspoort_nummer_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `NEDERLAND_PASPOORT_NUMMER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `NEDERLAND_PASPOORT_NUMMER_LENGTH` | `the wrong number of characters` | yes |
| `NEDERLAND_PASPOORT_NUMMER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `NEDERLAND_PASPOORT_NUMMER_DATE` | `an embedded date that is not a real calendar date` | no |
| `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `SPECI2014` | `NEDERLAND_PASPOORT_NUMMER_OK` |
| `SPOCI2014` | `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` |
| `S1ECI2014` | `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` |
| `SPECI201X` | `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` |
| `SPECI201` | `NEDERLAND_PASPOORT_NUMMER_LENGTH` |
| `§PECI2014` | `NEDERLAND_PASPOORT_NUMMER_CHARACTERS` |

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
2. the code in `src/nederland_paspoort_nummer.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
- Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` component documentation.
