# bharat-ayushman-bharat-health-account-number-with-c

Validate the **Ayushman Bharat Health Account (ABHA) Number** of **India** — आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) (भारत (Bhārat)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`bharat-ayushman-bharat-health-account-number`](https://github.com/publicprojects-io/bharat-ayushman-bharat-health-account-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

**Where to find it:** Shown on the ABHA card downloaded from the ABHA portal or app, and asked for at hospital and clinic registration.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Ayushman Bharat Health Account (ABHA) Number |
| Native name | आयुष्मान भारत स्वास्थ्य खाता संख्या (ABHA Number) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/bharat_ayushman_bharat_health_account_number.h` and `src/bharat_ayushman_bharat_health_account_number.c` into your project, or build the static library:

```sh
make            # build/libbharat_ayushman_bharat_health_account_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "bharat_ayushman_bharat_health_account_number.h"`.

## Quick start

```c
#include "bharat_ayushman_bharat_health_account_number.h"

/* A well-formed value passes. */
bharat_ayushman_bharat_health_account_number_validate("12-3456-7890-1234"); /* BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK */
bharat_ayushman_bharat_health_account_number_is_valid("12-3456-7890-1234"); /* true */

/* A malformed value fails with the rule it broke. */
bharat_ayushman_bharat_health_account_number_validate("§2-3456-7890-1234"); /* BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "bharat_ayushman_bharat_health_account_number.h"

void example_validate(void) {
    const char *typed = "12-3456-7890-1234";
    if (bharat_ayushman_bharat_health_account_number_validate(typed) == BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(bharat_ayushman_bharat_health_account_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "bharat_ayushman_bharat_health_account_number.h"

static const char *message(bharat_ayushman_bharat_health_account_number_result result) {
    switch (result) {
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK:
        return "";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(bharat_ayushman_bharat_health_account_number_validate("§2-3456-7890-1234")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "bharat_ayushman_bharat_health_account_number.h"

void example_parse(void) {
    bharat_ayushman_bharat_health_account_number_value id;
    if (bharat_ayushman_bharat_health_account_number_parse("12-3456-7890-1234", &id) == BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "12345678901234") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "bharat_ayushman_bharat_health_account_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = bharat_ayushman_bharat_health_account_number_compact("12-3456-7890-1234", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "12345678901234") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "bharat_ayushman_bharat_health_account_number.h"

void example_many(void) {
    const char *inputs[] = {"12-3456-7890-1234", "§2-3456-7890-1234", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (bharat_ayushman_bharat_health_account_number_is_valid(inputs[i])) {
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
#include "bharat_ayushman_bharat_health_account_number.h"

void example_describe(void) {
    bharat_ayushman_bharat_health_account_number_result result = bharat_ayushman_bharat_health_account_number_validate("§2-3456-7890-1234");
    assert(result == BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(bharat_ayushman_bharat_health_account_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12-3456-7890-1234` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK` |
| `1234567890123` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH` |
| `§2-3456-7890-1234` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS` |

## Format

Fourteen digits, written NN-NNNN-NNNN-NNNN, issued by the National Health Authority under the Ayushman Bharat Digital Mission. No check-digit algorithm is published, so only the length and digits can be checked. Do not confuse it with the ABHA address, a handle such as name@abdm.

## Validation rules

Fourteen digits, written NN-NNNN-NNNN-NNNN: the Ayushman Bharat Health Account (ABHA) number issued by the National Health Authority. No check-digit algorithm is published, so only the length and the digits are checked. Not the ABHA address (name@abdm).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§2-3456-7890-1234` |
| `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH` | too few or too many characters once separators are removed | `1234567890123` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `bharat_ayushman_bharat_health_account_number_result bharat_ayushman_bharat_health_account_number_validate(const char *value)` | Check a value: `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool bharat_ayushman_bharat_health_account_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t bharat_ayushman_bharat_health_account_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `bharat_ayushman_bharat_health_account_number_validate_n`, `bharat_ayushman_bharat_health_account_number_is_valid_n`, `bharat_ayushman_bharat_health_account_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `bharat_ayushman_bharat_health_account_number_result bharat_ayushman_bharat_health_account_number_parse(const char *value, bharat_ayushman_bharat_health_account_number_value *out)` | Validate and keep the compact form in a `bharat_ayushman_bharat_health_account_number_value`. |
| `const char *bharat_ayushman_bharat_health_account_number_describe(bharat_ayushman_bharat_health_account_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `bharat_ayushman_bharat_health_account_number_result` | `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_OK` (0), `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS`, `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_LENGTH`, `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHECKSUM`, `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_DATE`, `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `bharat_ayushman_bharat_health_account_number_` or `BHARAT_AYUSHMAN_BHARAT_HEALTH_ACCOUNT_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/bharat_ayushman_bharat_health_account_number.h`.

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
- **Same as Rust.** Results match the Rust crate `bharat-ayushman-bharat-health-account-number` for every input.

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

- [Ayushman Bharat Digital Mission](https://en.wikipedia.org/wiki/Ayushman_Bharat_Digital_Mission)
- [Specification](spec/index.md)
- Lily Design System `bharat-ayushman-bharat-health-account-number-input` and `bharat-ayushman-bharat-health-account-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
