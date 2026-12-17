# bharat-aadhaar-with-c

Validate the **Aadhaar** of **India** — आधार (Aadhaar) (भारत (Bhārat)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`bharat-aadhaar`](https://github.com/publicprojects-io/bharat-aadhaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that (unlike a simple weighted sum) detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI); increasingly required to enrol in government health schemes such as Ayushman Bharat.

**Where to find it:** Printed on the Aadhaar letter/card issued by UIDAI, and retrievable through the mAadhaar app and UIDAI's online portal.

| | |
|---|---|
| Country | India (भारत (Bhārat)), ISO 3166 code `IN` |
| Identifier | Aadhaar |
| Native name | आधार (Aadhaar) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/bharat_aadhaar.h` and `src/bharat_aadhaar.c` into your project, or build the static library:

```sh
make            # build/libbharat_aadhaar.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "bharat_aadhaar.h"`.

## Quick start

```c
#include "bharat_aadhaar.h"

/* A well-formed value passes. */
bharat_aadhaar_validate("2341 2341 2346"); /* BHARAT_AADHAAR_OK */
bharat_aadhaar_is_valid("2341 2341 2346"); /* true */

/* A malformed value fails with the rule it broke. */
bharat_aadhaar_validate("§341 2341 2346"); /* BHARAT_AADHAAR_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "bharat_aadhaar.h"

void example_validate(void) {
    const char *typed = "2341 2341 2346";
    if (bharat_aadhaar_validate(typed) == BHARAT_AADHAAR_OK) {
        /* Accept the value. */
    }
    assert(bharat_aadhaar_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "bharat_aadhaar.h"

static const char *message(bharat_aadhaar_result result) {
    switch (result) {
    case BHARAT_AADHAAR_OK:
        return "";
    case BHARAT_AADHAAR_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case BHARAT_AADHAAR_LENGTH:
        return "This number has the wrong number of characters.";
    case BHARAT_AADHAAR_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case BHARAT_AADHAAR_DATE:
        return "The date of birth in this number is not a real date.";
    case BHARAT_AADHAAR_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(bharat_aadhaar_validate("§341 2341 2346")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "bharat_aadhaar.h"

void example_parse(void) {
    bharat_aadhaar_value id;
    if (bharat_aadhaar_parse("2341 2341 2346", &id) == BHARAT_AADHAAR_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "234123412346") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "bharat_aadhaar.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = bharat_aadhaar_compact("2341 2341 2346", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "234123412346") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "bharat_aadhaar.h"

void example_many(void) {
    const char *inputs[] = {"2341 2341 2346", "§341 2341 2346", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (bharat_aadhaar_is_valid(inputs[i])) {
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
#include "bharat_aadhaar.h"

void example_describe(void) {
    bharat_aadhaar_result result = bharat_aadhaar_validate("§341 2341 2346");
    assert(result == BHARAT_AADHAAR_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(bharat_aadhaar_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2341 2341 2346` | `BHARAT_AADHAAR_OK` |
| `2345678901` | `BHARAT_AADHAAR_LENGTH` |
| `23456789012x` | `BHARAT_AADHAAR_CHARACTERS` |
| `1341 2341 2346` | `BHARAT_AADHAAR_STRUCTURE` |
| `2341 2341 2345` | `BHARAT_AADHAAR_CHECKSUM` |
| `§341 2341 2346` | `BHARAT_AADHAAR_CHARACTERS` |

## Format

Twelve digits, the first of which is never 0 or 1. The twelfth digit is a check digit computed with the Verhoeff algorithm, a checksum that detects every single-digit error and every adjacent-digit transposition. Issued by the Unique Identification Authority of India (UIDAI).

## Validation rules

Twelve digits, the first 2 to 9, the last a Verhoeff check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BHARAT_AADHAAR_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `23456789012x` |
| `BHARAT_AADHAAR_LENGTH` | too few or too many characters once separators are removed | `2345678901` |
| `BHARAT_AADHAAR_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1341 2341 2346` |
| `BHARAT_AADHAAR_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `2341 2341 2345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `bharat_aadhaar_result bharat_aadhaar_validate(const char *value)` | Check a value: `BHARAT_AADHAAR_OK`, or the kind of the first rule it broke. |
| `bool bharat_aadhaar_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t bharat_aadhaar_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `bharat_aadhaar_validate_n`, `bharat_aadhaar_is_valid_n`, `bharat_aadhaar_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `bharat_aadhaar_result bharat_aadhaar_parse(const char *value, bharat_aadhaar_value *out)` | Validate and keep the compact form in a `bharat_aadhaar_value`. |
| `const char *bharat_aadhaar_describe(bharat_aadhaar_result result)` | A short description of the rule, which never contains any part of the input. |
| `bharat_aadhaar_result` | `BHARAT_AADHAAR_OK` (0), `BHARAT_AADHAAR_CHARACTERS`, `BHARAT_AADHAAR_LENGTH`, `BHARAT_AADHAAR_CHECKSUM`, `BHARAT_AADHAAR_DATE`, `BHARAT_AADHAAR_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `BHARAT_AADHAAR_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `bharat_aadhaar_` or `BHARAT_AADHAAR_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/bharat_aadhaar.h`.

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
- **Same as Rust.** Results match the Rust crate `bharat-aadhaar` for every input.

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

- [Aadhaar](https://en.wikipedia.org/wiki/Aadhaar)
- [Specification](spec/index.md)
- Lily Design System `bharat-aadhaar-input` and `bharat-aadhaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
