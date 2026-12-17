# tuaisceart-eireann-health-and-care-number-with-c

Validate the **Health and Care (H&C) Number** of **Tuaisceart Eireann** — Health and Care (H&C) Number (Tuaisceart Eireann / Tuaisceart Éireann) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`tuaisceart-eireann-health-and-care-number`](https://github.com/publicprojects-io/tuaisceart-eireann-health-and-care-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit identifier in the same 3-3-4 format as the NHS number, whose first nine digits come from a reserved range (320 000 001 to 399 999 999) plus a Modulus-11 check digit, and used across Health and Social Care Tuaisceart Eireann (HSCNI).

**Where to find it:** HSCNI medical card, GP correspondence, hospital appointment letters, and prescriptions across Tuaisceart Eireann.

| | |
|---|---|
| Country | Tuaisceart Eireann (Tuaisceart Eireann / Tuaisceart Éireann), ISO 3166 code `GB-NIR` |
| Identifier | Health and Care (H&C) Number |
| Native name | Health and Care (H&C) Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/tuaisceart_eireann_health_and_care_number.h` and `src/tuaisceart_eireann_health_and_care_number.c` into your project, or build the static library:

```sh
make            # build/libtuaisceart_eireann_health_and_care_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "tuaisceart_eireann_health_and_care_number.h"`.

## Quick start

```c
#include "tuaisceart_eireann_health_and_care_number.h"

/* A well-formed value passes. */
tuaisceart_eireann_health_and_care_number_validate("943 476 5919"); /* TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK */
tuaisceart_eireann_health_and_care_number_is_valid("943 476 5919"); /* true */

/* A malformed value fails with the rule it broke. */
tuaisceart_eireann_health_and_care_number_validate("§43 476 5919"); /* TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "tuaisceart_eireann_health_and_care_number.h"

void example_validate(void) {
    const char *typed = "943 476 5919";
    if (tuaisceart_eireann_health_and_care_number_validate(typed) == TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(tuaisceart_eireann_health_and_care_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "tuaisceart_eireann_health_and_care_number.h"

static const char *message(tuaisceart_eireann_health_and_care_number_result result) {
    switch (result) {
    case TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK:
        return "";
    case TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(tuaisceart_eireann_health_and_care_number_validate("§43 476 5919")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "tuaisceart_eireann_health_and_care_number.h"

void example_parse(void) {
    tuaisceart_eireann_health_and_care_number_value id;
    if (tuaisceart_eireann_health_and_care_number_parse("943 476 5919", &id) == TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "9434765919") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "tuaisceart_eireann_health_and_care_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = tuaisceart_eireann_health_and_care_number_compact("943 476 5919", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "9434765919") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "tuaisceart_eireann_health_and_care_number.h"

void example_many(void) {
    const char *inputs[] = {"943 476 5919", "§43 476 5919", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (tuaisceart_eireann_health_and_care_number_is_valid(inputs[i])) {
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
#include "tuaisceart_eireann_health_and_care_number.h"

void example_describe(void) {
    tuaisceart_eireann_health_and_care_number_result result = tuaisceart_eireann_health_and_care_number_validate("§43 476 5919");
    assert(result == TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(tuaisceart_eireann_health_and_care_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `943 476 5919` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `9434765919` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `943 476 5900` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `999 999 9999` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `943 476 5918` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `943 476 5960` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `943 476 591` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH` |
| `943 476 59190` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH` |
| `943 476 591X` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` |
| (empty string) | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` |
| `9434765080` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` |
| `9434765030` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `9434765918` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` |
| `§43 476 5919` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` |

## Format

10 digits in 3-3-4 format with a Modulus-11 check digit, drawn from the HSCNI reserved range.

## Validation rules

Ten digits, the tenth a Modulus-11 check digit over the first nine with weights 10 down to 2. A remainder that would give check digit 10 is never issued, so it is invalid.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `943 476 591X` |
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH` | too few or too many characters once separators are removed | `943 476 591` |
| `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `943 476 5918` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `tuaisceart_eireann_health_and_care_number_result tuaisceart_eireann_health_and_care_number_validate(const char *value)` | Check a value: `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool tuaisceart_eireann_health_and_care_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t tuaisceart_eireann_health_and_care_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `tuaisceart_eireann_health_and_care_number_validate_n`, `tuaisceart_eireann_health_and_care_number_is_valid_n`, `tuaisceart_eireann_health_and_care_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `tuaisceart_eireann_health_and_care_number_result tuaisceart_eireann_health_and_care_number_parse(const char *value, tuaisceart_eireann_health_and_care_number_value *out)` | Validate and keep the compact form in a `tuaisceart_eireann_health_and_care_number_value`. |
| `const char *tuaisceart_eireann_health_and_care_number_describe(tuaisceart_eireann_health_and_care_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `tuaisceart_eireann_health_and_care_number_result` | `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_OK` (0), `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS`, `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_LENGTH`, `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHECKSUM`, `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_DATE`, `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `tuaisceart_eireann_health_and_care_number_` or `TUAISCEART_EIREANN_HEALTH_AND_CARE_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/tuaisceart_eireann_health_and_care_number.h`.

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
- **Same as Rust.** Results match the Rust crate `tuaisceart-eireann-health-and-care-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Health and Social Care (Tuaisceart Eireann)](https://en.wikipedia.org/wiki/Health_and_Social_Care_(Northern_Ireland))
- [Specification](spec/index.md)
- Lily Design System `tuaisceart-eireann-health-and-care-number-input` and `tuaisceart-eireann-health-and-care-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
