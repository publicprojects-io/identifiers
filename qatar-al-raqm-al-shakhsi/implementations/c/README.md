# qatar-al-raqm-al-shakhsi-with-c

Validate the **Qatar ID Number (QID)** of **Qatar** — الرقم الشخصي (al-Raqm al-Shakhṣī) (قطر (Qaṭar)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`qatar-al-raqm-al-shakhsi`](https://github.com/publicprojects-io/qatar-al-raqm-al-shakhsi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

**Where to find it:** Printed on the Qatar ID card for citizens and residents, and shown in the Metrash app.

| | |
|---|---|
| Country | Qatar (قطر (Qaṭar)), ISO 3166 code `QA` |
| Identifier | Qatar ID Number (QID) |
| Native name | الرقم الشخصي (al-Raqm al-Shakhṣī) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/qatar_al_raqm_al_shakhsi.h` and `src/qatar_al_raqm_al_shakhsi.c` into your project, or build the static library:

```sh
make            # build/libqatar_al_raqm_al_shakhsi.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "qatar_al_raqm_al_shakhsi.h"`.

## Quick start

```c
#include "qatar_al_raqm_al_shakhsi.h"

/* A well-formed value passes. */
qatar_al_raqm_al_shakhsi_validate("28563412345"); /* QATAR_AL_RAQM_AL_SHAKHSI_OK */
qatar_al_raqm_al_shakhsi_is_valid("28563412345"); /* true */

/* A malformed value fails with the rule it broke. */
qatar_al_raqm_al_shakhsi_validate("§8563412345"); /* QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "qatar_al_raqm_al_shakhsi.h"

void example_validate(void) {
    const char *typed = "28563412345";
    if (qatar_al_raqm_al_shakhsi_validate(typed) == QATAR_AL_RAQM_AL_SHAKHSI_OK) {
        /* Accept the value. */
    }
    assert(qatar_al_raqm_al_shakhsi_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "qatar_al_raqm_al_shakhsi.h"

static const char *message(qatar_al_raqm_al_shakhsi_result result) {
    switch (result) {
    case QATAR_AL_RAQM_AL_SHAKHSI_OK:
        return "";
    case QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case QATAR_AL_RAQM_AL_SHAKHSI_LENGTH:
        return "This number has the wrong number of characters.";
    case QATAR_AL_RAQM_AL_SHAKHSI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case QATAR_AL_RAQM_AL_SHAKHSI_DATE:
        return "The date of birth in this number is not a real date.";
    case QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(qatar_al_raqm_al_shakhsi_validate("§8563412345")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "qatar_al_raqm_al_shakhsi.h"

void example_parse(void) {
    qatar_al_raqm_al_shakhsi_value id;
    if (qatar_al_raqm_al_shakhsi_parse("28563412345", &id) == QATAR_AL_RAQM_AL_SHAKHSI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "28563412345") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "qatar_al_raqm_al_shakhsi.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = qatar_al_raqm_al_shakhsi_compact("28563412345", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "28563412345") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "qatar_al_raqm_al_shakhsi.h"

void example_many(void) {
    const char *inputs[] = {"28563412345", "§8563412345", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (qatar_al_raqm_al_shakhsi_is_valid(inputs[i])) {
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
#include "qatar_al_raqm_al_shakhsi.h"

void example_describe(void) {
    qatar_al_raqm_al_shakhsi_result result = qatar_al_raqm_al_shakhsi_validate("§8563412345");
    assert(result == QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(qatar_al_raqm_al_shakhsi_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `28563412345` | `QATAR_AL_RAQM_AL_SHAKHSI_OK` |
| `2856341234` | `QATAR_AL_RAQM_AL_SHAKHSI_LENGTH` |
| `18563412345` | `QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE` |
| `§8563412345` | `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS` |

## Format

Eleven digits issued by the Ministry of Interior: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

## Validation rules

Eleven digits, the Qatar ID (QID) personal number: a century digit (2 for the 1900s, 3 for the 2000s), two digits of the year of birth, a three-digit nationality code and a five-digit serial. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§8563412345` |
| `QATAR_AL_RAQM_AL_SHAKHSI_LENGTH` | too few or too many characters once separators are removed | `2856341234` |
| `QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `18563412345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `qatar_al_raqm_al_shakhsi_result qatar_al_raqm_al_shakhsi_validate(const char *value)` | Check a value: `QATAR_AL_RAQM_AL_SHAKHSI_OK`, or the kind of the first rule it broke. |
| `bool qatar_al_raqm_al_shakhsi_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t qatar_al_raqm_al_shakhsi_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `qatar_al_raqm_al_shakhsi_validate_n`, `qatar_al_raqm_al_shakhsi_is_valid_n`, `qatar_al_raqm_al_shakhsi_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `qatar_al_raqm_al_shakhsi_result qatar_al_raqm_al_shakhsi_parse(const char *value, qatar_al_raqm_al_shakhsi_value *out)` | Validate and keep the compact form in a `qatar_al_raqm_al_shakhsi_value`. |
| `const char *qatar_al_raqm_al_shakhsi_describe(qatar_al_raqm_al_shakhsi_result result)` | A short description of the rule, which never contains any part of the input. |
| `qatar_al_raqm_al_shakhsi_result` | `QATAR_AL_RAQM_AL_SHAKHSI_OK` (0), `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS`, `QATAR_AL_RAQM_AL_SHAKHSI_LENGTH`, `QATAR_AL_RAQM_AL_SHAKHSI_CHECKSUM`, `QATAR_AL_RAQM_AL_SHAKHSI_DATE`, `QATAR_AL_RAQM_AL_SHAKHSI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `QATAR_AL_RAQM_AL_SHAKHSI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `qatar_al_raqm_al_shakhsi_` or `QATAR_AL_RAQM_AL_SHAKHSI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/qatar_al_raqm_al_shakhsi.h`.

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
- **Same as Rust.** Results match the Rust crate `qatar-al-raqm-al-shakhsi` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `qatar-al-raqm-al-shakhsi-input` and `qatar-al-raqm-al-shakhsi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
