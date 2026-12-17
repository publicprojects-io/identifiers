# Spec: Permanent Account Number (PAN) (India) — C

- **Package**: `bharat-permanent-account-number-with-c`
- **Source**: [`src/bharat_permanent_account_number.c`](../src/bharat_permanent_account_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `bharat-permanent-account-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `bharat-permanent-account-number` components and validator; [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | India (भारत (Bhārat)) |
| ISO 3166 code | `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published |

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

Where a person finds it: Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Normalization

### `size_t bharat_permanent_account_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `ABCPE1234F` | `ABCPE1234F` |

## Contract

### `bharat_permanent_account_number_result bharat_permanent_account_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.
- The rules are tried in this order and the first broken is returned:

1. `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE`: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK`, `Err(Error::K)` ↔ `BHARAT_PERMANENT_ACCOUNT_NUMBER_K`).

- `bharat_permanent_account_number_validate` returns `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS`.
- `bharat_permanent_account_number_is_valid(x)` is true exactly when `bharat_permanent_account_number_validate(x)` is `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK`.
- `bharat_permanent_account_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `bharat_permanent_account_number_parse(x, &v)` returns what `bharat_permanent_account_number_validate(x)` returns; on `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `bharat_permanent_account_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | no |
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | yes |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `ABCPE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` |
| `ABCPE1234` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH` |
| `ABCPE12345` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` |
| `ABCXE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` |
| `ABCPE0000F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` |
| `ABCCE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` |
| `§BCPE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS` |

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
2. the code in `src/bharat_permanent_account_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` component documentation.
