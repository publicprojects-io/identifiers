# bharat-permanent-account-number-with-c

Validate the **Permanent Account Number (PAN)** of **India** — Permanent Account Number (PAN) (भारत (Bhārat)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`bharat-permanent-account-number`](https://github.com/publicprojects-io/bharat-permanent-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

**Where to find it:** Printed on the PAN card and e-PAN, and on tax returns, Form 16 and TDS certificates, bank account opening forms and invoices.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Permanent Account Number (PAN) |
| Native name | Permanent Account Number (PAN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/bharat_permanent_account_number.h` and `src/bharat_permanent_account_number.c` into your project, or build the static library:

```sh
make            # build/libbharat_permanent_account_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "bharat_permanent_account_number.h"`.

## Quick start

```c
#include "bharat_permanent_account_number.h"

/* A well-formed value passes. */
bharat_permanent_account_number_validate("ABCPE1234F"); /* BHARAT_PERMANENT_ACCOUNT_NUMBER_OK */
bharat_permanent_account_number_is_valid("ABCPE1234F"); /* true */

/* A malformed value fails with the rule it broke. */
bharat_permanent_account_number_validate("§BCPE1234F"); /* BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "bharat_permanent_account_number.h"

void example_validate(void) {
    const char *typed = "ABCPE1234F";
    if (bharat_permanent_account_number_validate(typed) == BHARAT_PERMANENT_ACCOUNT_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(bharat_permanent_account_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "bharat_permanent_account_number.h"

static const char *message(bharat_permanent_account_number_result result) {
    switch (result) {
    case BHARAT_PERMANENT_ACCOUNT_NUMBER_OK:
        return "";
    case BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case BHARAT_PERMANENT_ACCOUNT_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case BHARAT_PERMANENT_ACCOUNT_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(bharat_permanent_account_number_validate("§BCPE1234F")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "bharat_permanent_account_number.h"

void example_parse(void) {
    bharat_permanent_account_number_value id;
    if (bharat_permanent_account_number_parse("ABCPE1234F", &id) == BHARAT_PERMANENT_ACCOUNT_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "ABCPE1234F") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "bharat_permanent_account_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = bharat_permanent_account_number_compact("ABCPE1234F", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "ABCPE1234F") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "bharat_permanent_account_number.h"

void example_many(void) {
    const char *inputs[] = {"ABCPE1234F", "§BCPE1234F", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (bharat_permanent_account_number_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "bharat_permanent_account_number.h"

void example_describe(void) {
    bharat_permanent_account_number_result result = bharat_permanent_account_number_validate("§BCPE1234F");
    assert(result == BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(bharat_permanent_account_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ABCPE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` |
| `ABCPE1234` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH` |
| `ABCPE12345` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` |
| `ABCXE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` |
| `ABCPE0000F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` |
| `ABCCE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` |
| `§BCPE1234F` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS` |

## Format

Ten characters, AAAAA9999A, issued by the Income Tax Department: a three-letter series, a letter for the holder's status (P for an individual), the first letter of the surname or name, a four-digit serial from 0001 to 9999 and a check letter whose algorithm is not published.

## Validation rules

Ten characters, AAAAA9999A: a three-letter series, a letter for the holder's status (P individual, C company, H Hindu undivided family, F firm, A association of persons, T trust, B body of individuals, L local authority, J artificial juridical person, G government), the first letter of the surname or name, a serial from 0001 to 9999 and a check letter whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BCPE1234F` |
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH` | too few or too many characters once separators are removed | `ABCPE1234` |
| `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `ABCPE12345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `bharat_permanent_account_number_result bharat_permanent_account_number_validate(const char *value)` | Check a value: `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool bharat_permanent_account_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t bharat_permanent_account_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `bharat_permanent_account_number_validate_n`, `bharat_permanent_account_number_is_valid_n`, `bharat_permanent_account_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `bharat_permanent_account_number_result bharat_permanent_account_number_parse(const char *value, bharat_permanent_account_number_value *out)` | Validate and keep the compact form in a `bharat_permanent_account_number_value`. |
| `const char *bharat_permanent_account_number_describe(bharat_permanent_account_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `bharat_permanent_account_number_result` | `BHARAT_PERMANENT_ACCOUNT_NUMBER_OK` (0), `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS`, `BHARAT_PERMANENT_ACCOUNT_NUMBER_LENGTH`, `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHECKSUM`, `BHARAT_PERMANENT_ACCOUNT_NUMBER_DATE`, `BHARAT_PERMANENT_ACCOUNT_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `BHARAT_PERMANENT_ACCOUNT_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `bharat_permanent_account_number_` or `BHARAT_PERMANENT_ACCOUNT_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/bharat_permanent_account_number.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
- **Same as Rust.** Results match the Rust crate `bharat-permanent-account-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Permanent account number](https://en.wikipedia.org/wiki/Permanent_account_number)
- [Specification](spec/index.md)
- Lily Design System `bharat-permanent-account-number-input` and `bharat-permanent-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
