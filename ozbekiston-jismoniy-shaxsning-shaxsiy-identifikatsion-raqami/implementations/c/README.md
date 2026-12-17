# ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-with-c

Validate the **Personal Identification Number of an Individual (PINFL)** of **Uzbekistan** — Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) (Oʻzbekiston) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami`](https://github.com/publicprojects-io/ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

**Where to find it:** Printed on the back of the ID card and in the machine-readable zone of the passport, and used as the personal tax number.

| | |
|---|---|
| Country | Uzbekistan (Oʻzbekiston), ISO 3166 code `UZ` |
| Identifier | Personal Identification Number of an Individual (PINFL) |
| Native name | Jismoniy shaxsning shaxsiy identifikatsion raqami (JShShIR) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h` and `src/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.c` into your project, or build the static library:

```sh
make            # build/libozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"`.

## Quick start

```c
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

/* A well-formed value passes. */
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate("31234567890123"); /* OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK */
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid("31234567890123"); /* true */

/* A malformed value fails with the rule it broke. */
ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate("§1234567890123"); /* OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

void example_validate(void) {
    const char *typed = "31234567890123";
    if (ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(typed) == OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK) {
        /* Accept the value. */
    }
    assert(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

static const char *message(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result result) {
    switch (result) {
    case OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK:
        return "";
    case OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH:
        return "This number has the wrong number of characters.";
    case OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_DATE:
        return "The date of birth in this number is not a real date.";
    case OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate("§1234567890123")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

void example_parse(void) {
    ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value id;
    if (ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_parse("31234567890123", &id) == OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "31234567890123") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact("31234567890123", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "31234567890123") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

void example_many(void) {
    const char *inputs[] = {"31234567890123", "§1234567890123", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid(inputs[i])) {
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
#include "ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h"

void example_describe(void) {
    ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result result = ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate("§1234567890123");
    assert(result == OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `31234567890123` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK` |
| `3123456789012` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH` |
| `01234567890123` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE` |
| `§1234567890123` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS` |

## Format

Fourteen digits in five groups (Cabinet of Ministers Resolution No. 177 of 2022): a first digit from 1 to 6 for sex and century of birth, then groups for the date of birth and the issuing district, a three-digit sequence and a final check digit. The check-digit formula is not published, so check the length, the digits and the first digit's range.

## Validation rules

Fourteen digits: a first digit from 1 to 6 for sex and century of birth, then the date of birth, the issuing district, a sequence and a check digit. The check-digit formula is not published, so the length, the digits and the first digit's range are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567890123` |
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH` | too few or too many characters once separators are removed | `3123456789012` |
| `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate(const char *value)` | Check a value: `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK`, or the kind of the first rule it broke. |
| `bool ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_validate_n`, `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_is_valid_n`, `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_parse(const char *value, ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value *out)` | Validate and keep the compact form in a `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_value`. |
| `const char *ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_describe(ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result result)` | A short description of the rule, which never contains any part of the input. |
| `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_result` | `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_OK` (0), `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS`, `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_LENGTH`, `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHECKSUM`, `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_DATE`, `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami_` or `OZBEKISTON_JISMONIY_SHAXSNING_SHAXSIY_IDENTIFIKATSION_RAQAMI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/ozbekiston_jismoniy_shaxsning_shaxsiy_identifikatsion_raqami.h`.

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
- **Same as Rust.** Results match the Rust crate `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami` for every input.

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

- [Kun.uz: Where to find your PINFL](https://kun.uz/en/news/2026/01/26/how-to-find-your-pinfl)
- [Specification](spec/index.md)
- Lily Design System `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-input` and `ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
