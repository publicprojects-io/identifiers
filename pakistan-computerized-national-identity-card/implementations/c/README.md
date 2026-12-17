# pakistan-computerized-national-identity-card-with-c

Validate the **Computerized National Identity Card Number (CNIC)** of **Pakistan** — قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) (پاکستان (Pākistān)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`pakistan-computerized-national-identity-card`](https://github.com/publicprojects-io/pakistan-computerized-national-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the Computerized National Identity Card (CNIC) issued by NADRA, and asked for by hospitals, banks, schools and government services.

| | |
|---|---|
| Country | Pakistan (پاکستان (Pākistān)), ISO 3166 code `PK` |
| Identifier | Computerized National Identity Card Number (CNIC) |
| Native name | قومی شناختی کارڈ نمبر (Qaumī Shanākhtī Card Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/pakistan_computerized_national_identity_card.h` and `src/pakistan_computerized_national_identity_card.c` into your project, or build the static library:

```sh
make            # build/libpakistan_computerized_national_identity_card.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "pakistan_computerized_national_identity_card.h"`.

## Quick start

```c
#include "pakistan_computerized_national_identity_card.h"

/* A well-formed value passes. */
pakistan_computerized_national_identity_card_validate("35202-1234567-1"); /* PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK */
pakistan_computerized_national_identity_card_is_valid("35202-1234567-1"); /* true */

/* A malformed value fails with the rule it broke. */
pakistan_computerized_national_identity_card_validate("§5202-1234567-1"); /* PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "pakistan_computerized_national_identity_card.h"

void example_validate(void) {
    const char *typed = "35202-1234567-1";
    if (pakistan_computerized_national_identity_card_validate(typed) == PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK) {
        /* Accept the value. */
    }
    assert(pakistan_computerized_national_identity_card_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "pakistan_computerized_national_identity_card.h"

static const char *message(pakistan_computerized_national_identity_card_result result) {
    switch (result) {
    case PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK:
        return "";
    case PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH:
        return "This number has the wrong number of characters.";
    case PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_DATE:
        return "The date of birth in this number is not a real date.";
    case PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(pakistan_computerized_national_identity_card_validate("§5202-1234567-1")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "pakistan_computerized_national_identity_card.h"

void example_parse(void) {
    pakistan_computerized_national_identity_card_value id;
    if (pakistan_computerized_national_identity_card_parse("35202-1234567-1", &id) == PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "3520212345671") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "pakistan_computerized_national_identity_card.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = pakistan_computerized_national_identity_card_compact("35202-1234567-1", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "3520212345671") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "pakistan_computerized_national_identity_card.h"

void example_many(void) {
    const char *inputs[] = {"35202-1234567-1", "§5202-1234567-1", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (pakistan_computerized_national_identity_card_is_valid(inputs[i])) {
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
#include "pakistan_computerized_national_identity_card.h"

void example_describe(void) {
    pakistan_computerized_national_identity_card_result result = pakistan_computerized_national_identity_card_validate("§5202-1234567-1");
    assert(result == PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(pakistan_computerized_national_identity_card_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `35202-1234567-1` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK` |
| `352021234567` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH` |
| `0520212345671` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE` |
| `§5202-1234567-1` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS` |

## Format

Thirteen digits, written 12345-1234567-1: a five-digit locality code (province, division, district and tehsil), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

## Validation rules

Thirteen digits: a five-digit locality code (its first digit, the province, is 1 to 7), a seven-digit family number, and a final digit that is odd for a male and even for a female. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§5202-1234567-1` |
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH` | too few or too many characters once separators are removed | `352021234567` |
| `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0520212345671` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `pakistan_computerized_national_identity_card_result pakistan_computerized_national_identity_card_validate(const char *value)` | Check a value: `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK`, or the kind of the first rule it broke. |
| `bool pakistan_computerized_national_identity_card_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t pakistan_computerized_national_identity_card_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `pakistan_computerized_national_identity_card_validate_n`, `pakistan_computerized_national_identity_card_is_valid_n`, `pakistan_computerized_national_identity_card_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `pakistan_computerized_national_identity_card_result pakistan_computerized_national_identity_card_parse(const char *value, pakistan_computerized_national_identity_card_value *out)` | Validate and keep the compact form in a `pakistan_computerized_national_identity_card_value`. |
| `const char *pakistan_computerized_national_identity_card_describe(pakistan_computerized_national_identity_card_result result)` | A short description of the rule, which never contains any part of the input. |
| `pakistan_computerized_national_identity_card_result` | `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_OK` (0), `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS`, `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_LENGTH`, `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHECKSUM`, `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_DATE`, `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `pakistan_computerized_national_identity_card_` or `PAKISTAN_COMPUTERIZED_NATIONAL_IDENTITY_CARD_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/pakistan_computerized_national_identity_card.h`.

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
- **Same as Rust.** Results match the Rust crate `pakistan-computerized-national-identity-card` for every input.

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

- [Computerized National Identity Card](https://en.wikipedia.org/wiki/Computerized_National_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `pakistan-computerized-national-identity-card-input` and `pakistan-computerized-national-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
