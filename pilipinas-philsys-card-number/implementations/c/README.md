# pilipinas-philsys-card-number-with-c

Validate the **PhilSys Card Number (PCN)** of **Philippines** — PhilSys Card Number (PCN) (Pilipinas) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`pilipinas-philsys-card-number`](https://github.com/publicprojects-io/pilipinas-philsys-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

**Where to find it:** Printed on the front of the PhilID card and the ePhilID, and encoded in its signed QR code.

| | |
|---|---|
| Country | Philippines (Pilipinas), ISO 3166 code `PH` |
| Identifier | PhilSys Card Number (PCN) |
| Native name | PhilSys Card Number (PCN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/pilipinas_philsys_card_number.h` and `src/pilipinas_philsys_card_number.c` into your project, or build the static library:

```sh
make            # build/libpilipinas_philsys_card_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "pilipinas_philsys_card_number.h"`.

## Quick start

```c
#include "pilipinas_philsys_card_number.h"

/* A well-formed value passes. */
pilipinas_philsys_card_number_validate("1234-5678-9012-3456"); /* PILIPINAS_PHILSYS_CARD_NUMBER_OK */
pilipinas_philsys_card_number_is_valid("1234-5678-9012-3456"); /* true */

/* A malformed value fails with the rule it broke. */
pilipinas_philsys_card_number_validate("§234-5678-9012-3456"); /* PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "pilipinas_philsys_card_number.h"

void example_validate(void) {
    const char *typed = "1234-5678-9012-3456";
    if (pilipinas_philsys_card_number_validate(typed) == PILIPINAS_PHILSYS_CARD_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(pilipinas_philsys_card_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "pilipinas_philsys_card_number.h"

static const char *message(pilipinas_philsys_card_number_result result) {
    switch (result) {
    case PILIPINAS_PHILSYS_CARD_NUMBER_OK:
        return "";
    case PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case PILIPINAS_PHILSYS_CARD_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case PILIPINAS_PHILSYS_CARD_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case PILIPINAS_PHILSYS_CARD_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(pilipinas_philsys_card_number_validate("§234-5678-9012-3456")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "pilipinas_philsys_card_number.h"

void example_parse(void) {
    pilipinas_philsys_card_number_value id;
    if (pilipinas_philsys_card_number_parse("1234-5678-9012-3456", &id) == PILIPINAS_PHILSYS_CARD_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1234567890123456") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "pilipinas_philsys_card_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = pilipinas_philsys_card_number_compact("1234-5678-9012-3456", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1234567890123456") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "pilipinas_philsys_card_number.h"

void example_many(void) {
    const char *inputs[] = {"1234-5678-9012-3456", "§234-5678-9012-3456", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (pilipinas_philsys_card_number_is_valid(inputs[i])) {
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
#include "pilipinas_philsys_card_number.h"

void example_describe(void) {
    pilipinas_philsys_card_number_result result = pilipinas_philsys_card_number_validate("§234-5678-9012-3456");
    assert(result == PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(pilipinas_philsys_card_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234-5678-9012-3456` | `PILIPINAS_PHILSYS_CARD_NUMBER_OK` |
| `123456789012` | `PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH` |
| `§234-5678-9012-3456` | `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS` |

## Format

Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the PCN.

## Validation rules

Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It encodes nothing about the holder and no check digit is published. Do not collect the PSN.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234-5678-9012-3456` |
| `PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH` | too few or too many characters once separators are removed | `123456789012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `pilipinas_philsys_card_number_result pilipinas_philsys_card_number_validate(const char *value)` | Check a value: `PILIPINAS_PHILSYS_CARD_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool pilipinas_philsys_card_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t pilipinas_philsys_card_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `pilipinas_philsys_card_number_validate_n`, `pilipinas_philsys_card_number_is_valid_n`, `pilipinas_philsys_card_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `pilipinas_philsys_card_number_result pilipinas_philsys_card_number_parse(const char *value, pilipinas_philsys_card_number_value *out)` | Validate and keep the compact form in a `pilipinas_philsys_card_number_value`. |
| `const char *pilipinas_philsys_card_number_describe(pilipinas_philsys_card_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `pilipinas_philsys_card_number_result` | `PILIPINAS_PHILSYS_CARD_NUMBER_OK` (0), `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS`, `PILIPINAS_PHILSYS_CARD_NUMBER_LENGTH`, `PILIPINAS_PHILSYS_CARD_NUMBER_CHECKSUM`, `PILIPINAS_PHILSYS_CARD_NUMBER_DATE`, `PILIPINAS_PHILSYS_CARD_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `PILIPINAS_PHILSYS_CARD_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `pilipinas_philsys_card_number_` or `PILIPINAS_PHILSYS_CARD_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/pilipinas_philsys_card_number.h`.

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
- **Same as Rust.** Results match the Rust crate `pilipinas-philsys-card-number` for every input.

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

- [Philippine Identification System](https://en.wikipedia.org/wiki/Philippine_Identification_System)
- [Specification](spec/index.md)
- Lily Design System `pilipinas-philsys-card-number-input` and `pilipinas-philsys-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
