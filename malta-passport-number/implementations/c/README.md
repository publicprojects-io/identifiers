# malta-passport-number-with-c

Validate the **National Passport Number** of **Malta** — Numru tal-Passaport (Malta) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`malta-passport-number`](https://github.com/publicprojects-io/malta-passport-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Seven numerical digits, issued by Identity Malta (formerly the Civil Registration Directorate).

**Where to find it:** Maltese passport (Passaport) issued by Identity Malta.

| | |
|---|---|
| Country | Malta, ISO 3166 code `MT` |
| Identifier | National Passport Number |
| Native name | Numru tal-Passaport |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/malta_passport_number.h` and `src/malta_passport_number.c` into your project, or build the static library:

```sh
make            # build/libmalta_passport_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "malta_passport_number.h"`.

## Quick start

```c
#include "malta_passport_number.h"

/* A well-formed value passes. */
malta_passport_number_validate("1234567"); /* MALTA_PASSPORT_NUMBER_OK */
malta_passport_number_is_valid("1234567"); /* true */

/* A malformed value fails with the rule it broke. */
malta_passport_number_validate("§234567"); /* MALTA_PASSPORT_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "malta_passport_number.h"

void example_validate(void) {
    const char *typed = "1234567";
    if (malta_passport_number_validate(typed) == MALTA_PASSPORT_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(malta_passport_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "malta_passport_number.h"

static const char *message(malta_passport_number_result result) {
    switch (result) {
    case MALTA_PASSPORT_NUMBER_OK:
        return "";
    case MALTA_PASSPORT_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case MALTA_PASSPORT_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case MALTA_PASSPORT_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case MALTA_PASSPORT_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case MALTA_PASSPORT_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(malta_passport_number_validate("§234567")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "malta_passport_number.h"

void example_parse(void) {
    malta_passport_number_value id;
    if (malta_passport_number_parse("1234567", &id) == MALTA_PASSPORT_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1234567") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "malta_passport_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = malta_passport_number_compact("1234567", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1234567") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "malta_passport_number.h"

void example_many(void) {
    const char *inputs[] = {"1234567", "§234567", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (malta_passport_number_is_valid(inputs[i])) {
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
#include "malta_passport_number.h"

void example_describe(void) {
    malta_passport_number_result result = malta_passport_number_validate("§234567");
    assert(result == MALTA_PASSPORT_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(malta_passport_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567` | `MALTA_PASSPORT_NUMBER_OK` |
| `123456` | `MALTA_PASSPORT_NUMBER_LENGTH` |
| `§234567` | `MALTA_PASSPORT_NUMBER_CHARACTERS` |

## Format

7 numerical digits issued by the Civil Registration Directorate.

## Validation rules

Seven digits, issued by the Civil Registration Directorate. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MALTA_PASSPORT_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567` |
| `MALTA_PASSPORT_NUMBER_LENGTH` | too few or too many characters once separators are removed | `123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `malta_passport_number_result malta_passport_number_validate(const char *value)` | Check a value: `MALTA_PASSPORT_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool malta_passport_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t malta_passport_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `malta_passport_number_validate_n`, `malta_passport_number_is_valid_n`, `malta_passport_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `malta_passport_number_result malta_passport_number_parse(const char *value, malta_passport_number_value *out)` | Validate and keep the compact form in a `malta_passport_number_value`. |
| `const char *malta_passport_number_describe(malta_passport_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `malta_passport_number_result` | `MALTA_PASSPORT_NUMBER_OK` (0), `MALTA_PASSPORT_NUMBER_CHARACTERS`, `MALTA_PASSPORT_NUMBER_LENGTH`, `MALTA_PASSPORT_NUMBER_CHECKSUM`, `MALTA_PASSPORT_NUMBER_DATE`, `MALTA_PASSPORT_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `MALTA_PASSPORT_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `malta_passport_number_` or `MALTA_PASSPORT_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/malta_passport_number.h`.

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
- **Same as Rust.** Results match the Rust crate `malta-passport-number` for every input.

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

- [Maltese passport](https://en.wikipedia.org/wiki/Maltese_passport)
- [Specification](spec/index.md)
- Lily Design System `malta-passport-number-input` and `malta-passport-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
