# united-states-social-security-number-with-c

Validate the **Social Security Number (SSN)** of **United States** in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`united-states-social-security-number`](https://github.com/publicprojects-io/united-states-social-security-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine-digit number in XXX-XX-XXXX format issued by the Social Security Administration since 1936 to track workers' earnings; randomised since 2011. Now a de facto national identifier in the United States.

**Where to find it:** Social Security card, W-2 forms, tax returns (IRS Form 1040), payslips, and the SSA "my Social Security" portal.

| | |
|---|---|
| Country | United States, ISO 3166 code `US` |
| Identifier | Social Security Number (SSN) |
| Native name | Social Security Number (SSN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/united_states_social_security_number.h` and `src/united_states_social_security_number.c` into your project, or build the static library:

```sh
make            # build/libunited_states_social_security_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "united_states_social_security_number.h"`.

## Quick start

```c
#include "united_states_social_security_number.h"

/* A well-formed value passes. */
united_states_social_security_number_validate("123-45-6789"); /* UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK */
united_states_social_security_number_is_valid("123-45-6789"); /* true */

/* A malformed value fails with the rule it broke. */
united_states_social_security_number_validate("§23-45-6789"); /* UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "united_states_social_security_number.h"

void example_validate(void) {
    const char *typed = "123-45-6789";
    if (united_states_social_security_number_validate(typed) == UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(united_states_social_security_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "united_states_social_security_number.h"

static const char *message(united_states_social_security_number_result result) {
    switch (result) {
    case UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK:
        return "";
    case UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case UNITED_STATES_SOCIAL_SECURITY_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(united_states_social_security_number_validate("§23-45-6789")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "united_states_social_security_number.h"

void example_parse(void) {
    united_states_social_security_number_value id;
    if (united_states_social_security_number_parse("123-45-6789", &id) == UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "123456789") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "united_states_social_security_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = united_states_social_security_number_compact("123-45-6789", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "123456789") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "united_states_social_security_number.h"

void example_many(void) {
    const char *inputs[] = {"123-45-6789", "§23-45-6789", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (united_states_social_security_number_is_valid(inputs[i])) {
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
#include "united_states_social_security_number.h"

void example_describe(void) {
    united_states_social_security_number_result result = united_states_social_security_number_validate("§23-45-6789");
    assert(result == UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(united_states_social_security_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` |
| `899-99-9999` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` |
| `000-12-3456` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `666-12-3456` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `900-12-3456` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `123-00-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `123-45-0000` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `123-45-678` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH` |
| `123-45-678x` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` |
| `000-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `666-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `900-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` |
| `§23-45-6789` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` |

## Format

9 digits written XXX-XX-XXXX (3-digit area, 2-digit group, 4-digit serial); no published check digit.

## Validation rules

Nine digits as area (3), group (2) and serial (4). It has no check digit; the rules are an area of 001 to 899 other than 666, a group of 01 to 99 and a serial of 0001 to 9999.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123-45-678x` |
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH` | too few or too many characters once separators are removed | `123-45-678` |
| `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `000-12-3456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `united_states_social_security_number_result united_states_social_security_number_validate(const char *value)` | Check a value: `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool united_states_social_security_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t united_states_social_security_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `united_states_social_security_number_validate_n`, `united_states_social_security_number_is_valid_n`, `united_states_social_security_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `united_states_social_security_number_result united_states_social_security_number_parse(const char *value, united_states_social_security_number_value *out)` | Validate and keep the compact form in a `united_states_social_security_number_value`. |
| `const char *united_states_social_security_number_describe(united_states_social_security_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `united_states_social_security_number_result` | `UNITED_STATES_SOCIAL_SECURITY_NUMBER_OK` (0), `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS`, `UNITED_STATES_SOCIAL_SECURITY_NUMBER_LENGTH`, `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHECKSUM`, `UNITED_STATES_SOCIAL_SECURITY_NUMBER_DATE`, `UNITED_STATES_SOCIAL_SECURITY_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `UNITED_STATES_SOCIAL_SECURITY_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `united_states_social_security_number_` or `UNITED_STATES_SOCIAL_SECURITY_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/united_states_social_security_number.h`.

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
- **Same as Rust.** Results match the Rust crate `united-states-social-security-number` for every input.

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

- [Social Security number](https://en.wikipedia.org/wiki/Social_Security_number)
- [Specification](spec/index.md)
- Lily Design System `united-states-social-security-number-input` and `united-states-social-security-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
