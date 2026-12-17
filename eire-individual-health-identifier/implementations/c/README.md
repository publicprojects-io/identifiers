# eire-individual-health-identifier-with-c

Validate the **Individual Health Identifier (IHI)** of **Eire** — Individual Health Identifier (IHI) (Éire / Eire) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`eire-individual-health-identifier`](https://github.com/publicprojects-io/eire-individual-health-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit lifelong identifier created under the 2014 Health Identifiers Act and operated by the Health Service Executive (HSE) to uniquely identify every person using a health or social care service in Eire.

**Where to find it:** HSE correspondence, hospital and GP appointment letters, the National Shared Care Record, and patient-facing portals.

| | |
|---|---|
| Country | Eire (Éire / Eire), ISO 3166 code `IE` |
| Identifier | Individual Health Identifier (IHI) |
| Native name | Individual Health Identifier (IHI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/eire_individual_health_identifier.h` and `src/eire_individual_health_identifier.c` into your project, or build the static library:

```sh
make            # build/libeire_individual_health_identifier.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "eire_individual_health_identifier.h"`.

## Quick start

```c
#include "eire_individual_health_identifier.h"

/* A well-formed value passes. */
eire_individual_health_identifier_validate("1234567890"); /* EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK */
eire_individual_health_identifier_is_valid("1234567890"); /* true */

/* A malformed value fails with the rule it broke. */
eire_individual_health_identifier_validate("§234567890"); /* EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "eire_individual_health_identifier.h"

void example_validate(void) {
    const char *typed = "1234567890";
    if (eire_individual_health_identifier_validate(typed) == EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK) {
        /* Accept the value. */
    }
    assert(eire_individual_health_identifier_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "eire_individual_health_identifier.h"

static const char *message(eire_individual_health_identifier_result result) {
    switch (result) {
    case EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK:
        return "";
    case EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH:
        return "This number has the wrong number of characters.";
    case EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_DATE:
        return "The date of birth in this number is not a real date.";
    case EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(eire_individual_health_identifier_validate("§234567890")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "eire_individual_health_identifier.h"

void example_parse(void) {
    eire_individual_health_identifier_value id;
    if (eire_individual_health_identifier_parse("1234567890", &id) == EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1234567890") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "eire_individual_health_identifier.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = eire_individual_health_identifier_compact("1234567890", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1234567890") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "eire_individual_health_identifier.h"

void example_many(void) {
    const char *inputs[] = {"1234567890", "§234567890", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (eire_individual_health_identifier_is_valid(inputs[i])) {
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
#include "eire_individual_health_identifier.h"

void example_describe(void) {
    eire_individual_health_identifier_result result = eire_individual_health_identifier_validate("§234567890");
    assert(result == EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(eire_individual_health_identifier_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1234567890` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK` |
| `123456789` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH` |
| `§234567890` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS` |

## Format

10-digit lifelong identifier issued by the Health Service Executive (HSE); no published check-digit algorithm.

## Validation rules

Ten digits. The Health Service Executive does not publish a check algorithm.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§234567890` |
| `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH` | too few or too many characters once separators are removed | `123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `eire_individual_health_identifier_result eire_individual_health_identifier_validate(const char *value)` | Check a value: `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK`, or the kind of the first rule it broke. |
| `bool eire_individual_health_identifier_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t eire_individual_health_identifier_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `eire_individual_health_identifier_validate_n`, `eire_individual_health_identifier_is_valid_n`, `eire_individual_health_identifier_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `eire_individual_health_identifier_result eire_individual_health_identifier_parse(const char *value, eire_individual_health_identifier_value *out)` | Validate and keep the compact form in a `eire_individual_health_identifier_value`. |
| `const char *eire_individual_health_identifier_describe(eire_individual_health_identifier_result result)` | A short description of the rule, which never contains any part of the input. |
| `eire_individual_health_identifier_result` | `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_OK` (0), `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS`, `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_LENGTH`, `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHECKSUM`, `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_DATE`, `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `eire_individual_health_identifier_` or `EIRE_INDIVIDUAL_HEALTH_IDENTIFIER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/eire_individual_health_identifier.h`.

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
- **Same as Rust.** Results match the Rust crate `eire-individual-health-identifier` for every input.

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

- [Healthcare in Republic of Eire](https://en.wikipedia.org/wiki/Healthcare_in_Republic_of_Ireland)
- [Specification](spec/index.md)
- Lily Design System `eire-individual-health-identifier-input` and `eire-individual-health-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
