# slovensko-pas-with-c

Validate the **National Passport Number** of **Slovakia** — Cestovný pas (Slovensko) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`slovensko-pas`](https://github.com/publicprojects-io/slovensko-pas/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters in the format XXNNNNNNN — two block letters followed by seven digits — with a ten-year validity.

**Where to find it:** Slovak passport (Cestovný pas); citizens who hold two passports simultaneously will only find the document number on the first one.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | National Passport Number |
| Native name | Cestovný pas |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/slovensko_pas.h` and `src/slovensko_pas.c` into your project, or build the static library:

```sh
make            # build/libslovensko_pas.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "slovensko_pas.h"`.

## Quick start

```c
#include "slovensko_pas.h"

/* A well-formed value passes. */
slovensko_pas_validate("AB1234567"); /* SLOVENSKO_PAS_OK */
slovensko_pas_is_valid("AB1234567"); /* true */

/* A malformed value fails with the rule it broke. */
slovensko_pas_validate("§B1234567"); /* SLOVENSKO_PAS_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "slovensko_pas.h"

void example_validate(void) {
    const char *typed = "AB1234567";
    if (slovensko_pas_validate(typed) == SLOVENSKO_PAS_OK) {
        /* Accept the value. */
    }
    assert(slovensko_pas_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "slovensko_pas.h"

static const char *message(slovensko_pas_result result) {
    switch (result) {
    case SLOVENSKO_PAS_OK:
        return "";
    case SLOVENSKO_PAS_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SLOVENSKO_PAS_LENGTH:
        return "This number has the wrong number of characters.";
    case SLOVENSKO_PAS_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SLOVENSKO_PAS_DATE:
        return "The date of birth in this number is not a real date.";
    case SLOVENSKO_PAS_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(slovensko_pas_validate("§B1234567")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "slovensko_pas.h"

void example_parse(void) {
    slovensko_pas_value id;
    if (slovensko_pas_parse("AB1234567", &id) == SLOVENSKO_PAS_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "AB1234567") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "slovensko_pas.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = slovensko_pas_compact("AB1234567", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "AB1234567") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "slovensko_pas.h"

void example_many(void) {
    const char *inputs[] = {"AB1234567", "§B1234567", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (slovensko_pas_is_valid(inputs[i])) {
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
#include "slovensko_pas.h"

void example_describe(void) {
    slovensko_pas_result result = slovensko_pas_validate("§B1234567");
    assert(result == SLOVENSKO_PAS_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(slovensko_pas_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB1234567` | `SLOVENSKO_PAS_OK` |
| `AB123456` | `SLOVENSKO_PAS_LENGTH` |
| `0B1234567` | `SLOVENSKO_PAS_STRUCTURE` |
| `§B1234567` | `SLOVENSKO_PAS_CHARACTERS` |

## Format

9 characters in the format XXNNNNNNN: 2 block letters and 7 digits; valid for 10 years.

## Validation rules

Two upper-case letters followed by seven digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SLOVENSKO_PAS_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B1234567` |
| `SLOVENSKO_PAS_LENGTH` | too few or too many characters once separators are removed | `AB123456` |
| `SLOVENSKO_PAS_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B1234567` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `slovensko_pas_result slovensko_pas_validate(const char *value)` | Check a value: `SLOVENSKO_PAS_OK`, or the kind of the first rule it broke. |
| `bool slovensko_pas_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t slovensko_pas_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `slovensko_pas_validate_n`, `slovensko_pas_is_valid_n`, `slovensko_pas_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `slovensko_pas_result slovensko_pas_parse(const char *value, slovensko_pas_value *out)` | Validate and keep the compact form in a `slovensko_pas_value`. |
| `const char *slovensko_pas_describe(slovensko_pas_result result)` | A short description of the rule, which never contains any part of the input. |
| `slovensko_pas_result` | `SLOVENSKO_PAS_OK` (0), `SLOVENSKO_PAS_CHARACTERS`, `SLOVENSKO_PAS_LENGTH`, `SLOVENSKO_PAS_CHECKSUM`, `SLOVENSKO_PAS_DATE`, `SLOVENSKO_PAS_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SLOVENSKO_PAS_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `slovensko_pas_` or `SLOVENSKO_PAS_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/slovensko_pas.h`.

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
- **Same as Rust.** Results match the Rust crate `slovensko-pas` for every input.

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

- [Slovak passport](https://en.wikipedia.org/wiki/Slovak_passport)
- [Specification](spec/index.md)
- Lily Design System `slovensko-pas-input` and `slovensko-pas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
