# australia-individual-healthcare-identifier-with-c

Validate the **Individual Healthcare Identifier (IHI)** of **Australia** in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`australia-individual-healthcare-identifier`](https://github.com/publicprojects-io/australia-individual-healthcare-identifier/tree/main/implementations/rust): same rules, same results.

## Introduction

Unique 16-digit number assigned by the Healthcare Identifiers Service to each person receiving healthcare in Australia, used to link records in My Health Record and other national digital health services.

**Where to find it:** Medicare online account, the My Health Record portal, hospital admission paperwork, and clinical correspondence.

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Individual Healthcare Identifier (IHI) |
| Native name | Individual Healthcare Identifier (IHI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/australia_individual_healthcare_identifier.h` and `src/australia_individual_healthcare_identifier.c` into your project, or build the static library:

```sh
make            # build/libaustralia_individual_healthcare_identifier.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "australia_individual_healthcare_identifier.h"`.

## Quick start

```c
#include "australia_individual_healthcare_identifier.h"

/* A well-formed value passes. */
australia_individual_healthcare_identifier_validate("8003 6087 6543 2109"); /* AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK */
australia_individual_healthcare_identifier_is_valid("8003 6087 6543 2109"); /* true */

/* A malformed value fails with the rule it broke. */
australia_individual_healthcare_identifier_validate("§003 6087 6543 2109"); /* AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "australia_individual_healthcare_identifier.h"

void example_validate(void) {
    const char *typed = "8003 6087 6543 2109";
    if (australia_individual_healthcare_identifier_validate(typed) == AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK) {
        /* Accept the value. */
    }
    assert(australia_individual_healthcare_identifier_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "australia_individual_healthcare_identifier.h"

static const char *message(australia_individual_healthcare_identifier_result result) {
    switch (result) {
    case AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK:
        return "";
    case AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH:
        return "This number has the wrong number of characters.";
    case AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_DATE:
        return "The date of birth in this number is not a real date.";
    case AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(australia_individual_healthcare_identifier_validate("§003 6087 6543 2109")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "australia_individual_healthcare_identifier.h"

void example_parse(void) {
    australia_individual_healthcare_identifier_value id;
    if (australia_individual_healthcare_identifier_parse("8003 6087 6543 2109", &id) == AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "8003608765432109") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "australia_individual_healthcare_identifier.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = australia_individual_healthcare_identifier_compact("8003 6087 6543 2109", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "8003608765432109") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "australia_individual_healthcare_identifier.h"

void example_many(void) {
    const char *inputs[] = {"8003 6087 6543 2109", "§003 6087 6543 2109", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (australia_individual_healthcare_identifier_is_valid(inputs[i])) {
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
#include "australia_individual_healthcare_identifier.h"

void example_describe(void) {
    australia_individual_healthcare_identifier_result result = australia_individual_healthcare_identifier_validate("§003 6087 6543 2109");
    assert(result == AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(australia_individual_healthcare_identifier_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8003 6087 6543 2109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK` |
| `800360876543210` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH` |
| `0003608765432109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE` |
| `8003600765432109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM` |
| `§003 6087 6543 2109` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS` |

## Format

16 digits assigned by the Healthcare Identifiers Service.

## Validation rules

Sixteen digits beginning 800360 (the individual identifier prefix) and a Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§003 6087 6543 2109` |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH` | too few or too many characters once separators are removed | `800360876543210` |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0003608765432109` |
| `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8003600765432109` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `australia_individual_healthcare_identifier_result australia_individual_healthcare_identifier_validate(const char *value)` | Check a value: `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK`, or the kind of the first rule it broke. |
| `bool australia_individual_healthcare_identifier_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t australia_individual_healthcare_identifier_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `australia_individual_healthcare_identifier_validate_n`, `australia_individual_healthcare_identifier_is_valid_n`, `australia_individual_healthcare_identifier_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `australia_individual_healthcare_identifier_result australia_individual_healthcare_identifier_parse(const char *value, australia_individual_healthcare_identifier_value *out)` | Validate and keep the compact form in a `australia_individual_healthcare_identifier_value`. |
| `const char *australia_individual_healthcare_identifier_describe(australia_individual_healthcare_identifier_result result)` | A short description of the rule, which never contains any part of the input. |
| `australia_individual_healthcare_identifier_result` | `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_OK` (0), `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS`, `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_LENGTH`, `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHECKSUM`, `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_DATE`, `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `australia_individual_healthcare_identifier_` or `AUSTRALIA_INDIVIDUAL_HEALTHCARE_IDENTIFIER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/australia_individual_healthcare_identifier.h`.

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
- **Same as Rust.** Results match the Rust crate `australia-individual-healthcare-identifier` for every input.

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

- [My Health Record](https://en.wikipedia.org/wiki/My_Health_Record)
- [Specification](spec/index.md)
- Lily Design System `australia-individual-healthcare-identifier-input` and `australia-individual-healthcare-identifier-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
