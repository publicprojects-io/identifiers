# libya-al-raqm-al-watani-with-c

Validate the **National Number** of **Libya** — الرقم الوطني (al-Raqm al-Waṭanī) (ليبيا (Lībiyā)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`libya-al-raqm-al-watani`](https://github.com/publicprojects-io/libya-al-raqm-al-watani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

**Where to find it:** Printed on the family book, birth certificate and passport, and asked for by salary, banking and civil registry services.

| | |
|---|---|
| Country | Libya (ليبيا (Lībiyā)), ISO 3166 code `LY` |
| Identifier | National Number |
| Native name | الرقم الوطني (al-Raqm al-Waṭanī) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/libya_al_raqm_al_watani.h` and `src/libya_al_raqm_al_watani.c` into your project, or build the static library:

```sh
make            # build/liblibya_al_raqm_al_watani.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "libya_al_raqm_al_watani.h"`.

## Quick start

```c
#include "libya_al_raqm_al_watani.h"

/* A well-formed value passes. */
libya_al_raqm_al_watani_validate("119800012345"); /* LIBYA_AL_RAQM_AL_WATANI_OK */
libya_al_raqm_al_watani_is_valid("119800012345"); /* true */

/* A malformed value fails with the rule it broke. */
libya_al_raqm_al_watani_validate("§19800012345"); /* LIBYA_AL_RAQM_AL_WATANI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "libya_al_raqm_al_watani.h"

void example_validate(void) {
    const char *typed = "119800012345";
    if (libya_al_raqm_al_watani_validate(typed) == LIBYA_AL_RAQM_AL_WATANI_OK) {
        /* Accept the value. */
    }
    assert(libya_al_raqm_al_watani_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "libya_al_raqm_al_watani.h"

static const char *message(libya_al_raqm_al_watani_result result) {
    switch (result) {
    case LIBYA_AL_RAQM_AL_WATANI_OK:
        return "";
    case LIBYA_AL_RAQM_AL_WATANI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case LIBYA_AL_RAQM_AL_WATANI_LENGTH:
        return "This number has the wrong number of characters.";
    case LIBYA_AL_RAQM_AL_WATANI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case LIBYA_AL_RAQM_AL_WATANI_DATE:
        return "The date of birth in this number is not a real date.";
    case LIBYA_AL_RAQM_AL_WATANI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(libya_al_raqm_al_watani_validate("§19800012345")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "libya_al_raqm_al_watani.h"

void example_parse(void) {
    libya_al_raqm_al_watani_value id;
    if (libya_al_raqm_al_watani_parse("119800012345", &id) == LIBYA_AL_RAQM_AL_WATANI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "119800012345") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "libya_al_raqm_al_watani.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = libya_al_raqm_al_watani_compact("119800012345", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "119800012345") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "libya_al_raqm_al_watani.h"

void example_many(void) {
    const char *inputs[] = {"119800012345", "§19800012345", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (libya_al_raqm_al_watani_is_valid(inputs[i])) {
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
#include "libya_al_raqm_al_watani.h"

void example_describe(void) {
    libya_al_raqm_al_watani_result result = libya_al_raqm_al_watani_validate("§19800012345");
    assert(result == LIBYA_AL_RAQM_AL_WATANI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(libya_al_raqm_al_watani_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `119800012345` | `LIBYA_AL_RAQM_AL_WATANI_OK` |
| `11980001234` | `LIBYA_AL_RAQM_AL_WATANI_LENGTH` |
| `319800012345` | `LIBYA_AL_RAQM_AL_WATANI_STRUCTURE` |
| `118800012345` | `LIBYA_AL_RAQM_AL_WATANI_STRUCTURE` |
| `220050012345` | `LIBYA_AL_RAQM_AL_WATANI_OK` |
| `§19800012345` | `LIBYA_AL_RAQM_AL_WATANI_CHARACTERS` |

## Format

Twelve digits under Law 8 of 2014: a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

## Validation rules

Twelve digits (Law 8 of 2014, article 2): a sex digit (1 male, 2 female), the four-digit year of birth, a six-digit serial within that year and sex, and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LIBYA_AL_RAQM_AL_WATANI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§19800012345` |
| `LIBYA_AL_RAQM_AL_WATANI_LENGTH` | too few or too many characters once separators are removed | `11980001234` |
| `LIBYA_AL_RAQM_AL_WATANI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `319800012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `libya_al_raqm_al_watani_result libya_al_raqm_al_watani_validate(const char *value)` | Check a value: `LIBYA_AL_RAQM_AL_WATANI_OK`, or the kind of the first rule it broke. |
| `bool libya_al_raqm_al_watani_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t libya_al_raqm_al_watani_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `libya_al_raqm_al_watani_validate_n`, `libya_al_raqm_al_watani_is_valid_n`, `libya_al_raqm_al_watani_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `libya_al_raqm_al_watani_result libya_al_raqm_al_watani_parse(const char *value, libya_al_raqm_al_watani_value *out)` | Validate and keep the compact form in a `libya_al_raqm_al_watani_value`. |
| `const char *libya_al_raqm_al_watani_describe(libya_al_raqm_al_watani_result result)` | A short description of the rule, which never contains any part of the input. |
| `libya_al_raqm_al_watani_result` | `LIBYA_AL_RAQM_AL_WATANI_OK` (0), `LIBYA_AL_RAQM_AL_WATANI_CHARACTERS`, `LIBYA_AL_RAQM_AL_WATANI_LENGTH`, `LIBYA_AL_RAQM_AL_WATANI_CHECKSUM`, `LIBYA_AL_RAQM_AL_WATANI_DATE`, `LIBYA_AL_RAQM_AL_WATANI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `LIBYA_AL_RAQM_AL_WATANI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `libya_al_raqm_al_watani_` or `LIBYA_AL_RAQM_AL_WATANI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/libya_al_raqm_al_watani.h`.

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
- **Same as Rust.** Results match the Rust crate `libya-al-raqm-al-watani` for every input.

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
- Lily Design System `libya-al-raqm-al-watani-input` and `libya-al-raqm-al-watani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
