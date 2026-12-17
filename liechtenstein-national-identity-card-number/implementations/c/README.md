# liechtenstein-national-identity-card-number-with-c

Validate the **National Identity Card Number** of **Liechtenstein** — Identitätskarten-Nummer (Liechtenstein) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`liechtenstein-national-identity-card-number`](https://github.com/publicprojects-io/liechtenstein-national-identity-card-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Combination of 2 letters and 8 numbers, for example ID022143586. The number is regenerated on each renewal of the identity card.

**Where to find it:** Liechtenstein national identity card (Identitätskarte) issued by the Office of Civil Affairs (Amt für Zivilstandswesen).

| | |
|---|---|
| Country | Liechtenstein, ISO 3166 code `LI` |
| Identifier | National Identity Card Number |
| Native name | Identitätskarten-Nummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/liechtenstein_national_identity_card_number.h` and `src/liechtenstein_national_identity_card_number.c` into your project, or build the static library:

```sh
make            # build/libliechtenstein_national_identity_card_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "liechtenstein_national_identity_card_number.h"`.

## Quick start

```c
#include "liechtenstein_national_identity_card_number.h"

/* A well-formed value passes. */
liechtenstein_national_identity_card_number_validate("ID022143586"); /* LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK */
liechtenstein_national_identity_card_number_is_valid("ID022143586"); /* true */

/* A malformed value fails with the rule it broke. */
liechtenstein_national_identity_card_number_validate("§D022143586"); /* LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "liechtenstein_national_identity_card_number.h"

void example_validate(void) {
    const char *typed = "ID022143586";
    if (liechtenstein_national_identity_card_number_validate(typed) == LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(liechtenstein_national_identity_card_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "liechtenstein_national_identity_card_number.h"

static const char *message(liechtenstein_national_identity_card_number_result result) {
    switch (result) {
    case LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK:
        return "";
    case LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(liechtenstein_national_identity_card_number_validate("§D022143586")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "liechtenstein_national_identity_card_number.h"

void example_parse(void) {
    liechtenstein_national_identity_card_number_value id;
    if (liechtenstein_national_identity_card_number_parse("ID022143586", &id) == LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "ID022143586") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "liechtenstein_national_identity_card_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = liechtenstein_national_identity_card_number_compact("ID022143586", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "ID022143586") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "liechtenstein_national_identity_card_number.h"

void example_many(void) {
    const char *inputs[] = {"ID022143586", "§D022143586", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (liechtenstein_national_identity_card_number_is_valid(inputs[i])) {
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
#include "liechtenstein_national_identity_card_number.h"

void example_describe(void) {
    liechtenstein_national_identity_card_number_result result = liechtenstein_national_identity_card_number_validate("§D022143586");
    assert(result == LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(liechtenstein_national_identity_card_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `ID022143586` | `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK` |
| `ID0221435860` | `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_LENGTH` |
| `0D022143586` | `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_STRUCTURE` |
| `§D022143586` | `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS` |

## Format

2 letters followed by 8 digits (e.g. ID022143586); changes with each renewed card.

## Validation rules

Two upper-case letters followed by digits: eight by the published format, nine in the published example (ID022143586), so both are accepted. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§D022143586` |
| `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_LENGTH` | too few or too many characters once separators are removed | `ID0221435860` |
| `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0D022143586` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `liechtenstein_national_identity_card_number_result liechtenstein_national_identity_card_number_validate(const char *value)` | Check a value: `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool liechtenstein_national_identity_card_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t liechtenstein_national_identity_card_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `liechtenstein_national_identity_card_number_validate_n`, `liechtenstein_national_identity_card_number_is_valid_n`, `liechtenstein_national_identity_card_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `liechtenstein_national_identity_card_number_result liechtenstein_national_identity_card_number_parse(const char *value, liechtenstein_national_identity_card_number_value *out)` | Validate and keep the compact form in a `liechtenstein_national_identity_card_number_value`. |
| `const char *liechtenstein_national_identity_card_number_describe(liechtenstein_national_identity_card_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `liechtenstein_national_identity_card_number_result` | `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_OK` (0), `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS`, `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_LENGTH`, `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHECKSUM`, `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_DATE`, `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `liechtenstein_national_identity_card_number_` or `LIECHTENSTEIN_NATIONAL_IDENTITY_CARD_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/liechtenstein_national_identity_card_number.h`.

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
- **Same as Rust.** Results match the Rust crate `liechtenstein-national-identity-card-number` for every input.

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

- [National identity card](https://en.wikipedia.org/wiki/National_identity_card)
- [Specification](spec/index.md)
- Lily Design System `liechtenstein-national-identity-card-number-input` and `liechtenstein-national-identity-card-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
