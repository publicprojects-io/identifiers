# Spec: Civil Registration Number (Mongolia) — C

- **Package**: `mongol-registriin-dugaar-with-c`
- **Source**: [`src/mongol_registriin_dugaar.c`](../src/mongol_registriin_dugaar.c)
- **Status**: implemented
- **Twin**: the Rust crate `mongol-registriin-dugaar`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `mongol-registriin-dugaar` components and validator; [National identification number](https://en.wikipedia.org/wiki/National_identification_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)) |
| ISO 3166 code | `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published |

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

Where a person finds it: Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Normalization

### `size_t mongol_registriin_dugaar_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `УБ90010112` | `УБ90010112` |

## Contract

### `mongol_registriin_dugaar_result mongol_registriin_dugaar_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `MONGOL_REGISTRIIN_DUGAAR_LENGTH`: too few or too many characters once separators are removed.
3. `MONGOL_REGISTRIIN_DUGAAR_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.
4. `MONGOL_REGISTRIIN_DUGAAR_DATE`: the embedded date of birth is not a real calendar date.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `MONGOL_REGISTRIIN_DUGAAR_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `MONGOL_REGISTRIIN_DUGAAR_OK`, `Err(Error::K)` ↔ `MONGOL_REGISTRIIN_DUGAAR_K`).

- `mongol_registriin_dugaar_validate` returns `MONGOL_REGISTRIIN_DUGAAR_OK` (zero) or exactly one of the five error kinds; `NULL` gives `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS`.
- `mongol_registriin_dugaar_is_valid(x)` is true exactly when `mongol_registriin_dugaar_validate(x)` is `MONGOL_REGISTRIIN_DUGAAR_OK`.
- `mongol_registriin_dugaar_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `mongol_registriin_dugaar_parse(x, &v)` returns what `mongol_registriin_dugaar_validate(x)` returns; on `MONGOL_REGISTRIIN_DUGAAR_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `mongol_registriin_dugaar_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `MONGOL_REGISTRIIN_DUGAAR_LENGTH` | `the wrong number of characters` | yes |
| `MONGOL_REGISTRIIN_DUGAAR_CHECKSUM` | `the check digit or check letter does not match` | no |
| `MONGOL_REGISTRIIN_DUGAAR_DATE` | `an embedded date that is not a real calendar date` | yes |
| `MONGOL_REGISTRIIN_DUGAAR_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `УБ90010112` | `MONGOL_REGISTRIIN_DUGAAR_OK` |
| `УБ9001011` | `MONGOL_REGISTRIIN_DUGAAR_LENGTH` |
| `У190010112` | `MONGOL_REGISTRIIN_DUGAAR_STRUCTURE` |
| `УБ90130112` | `MONGOL_REGISTRIIN_DUGAAR_DATE` |
| `ӨҮ02270934` | `MONGOL_REGISTRIIN_DUGAAR_OK` |
| `уб90010112` | `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` |
| `UB90010112` | `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` |
| `§Б90010112` | `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` |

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
2. the code in `src/mongol_registriin_dugaar.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` component documentation.
