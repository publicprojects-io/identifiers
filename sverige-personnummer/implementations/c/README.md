# sverige-personnummer-with-c

Validate the **Personal Identity Number** of **Sweden** — Personnummer (Sverige) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`sverige-personnummer`](https://github.com/publicprojects-io/sverige-personnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

National identification number issued by Skatteverket since 1947, twelve digits CCYYMMDDZZZQ in automated data (or ten digits when the century is implicit). CCYYMMDD is the date of birth, ZZZ is the individual serial number whose third digit is odd for males and even for females, and Q is a Luhn check digit.

**Where to find it:** Passports, national ID cards, driving licences, health-care cards, payslips, and tax correspondence; held by the Swedish Tax Agency (Skatteverket).

| | |
|---|---|
| Country | Sweden (Sverige), ISO 3166 code `SE` |
| Identifier | Personal Identity Number |
| Native name | Personnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/sverige_personnummer.h` and `src/sverige_personnummer.c` into your project, or build the static library:

```sh
make            # build/libsverige_personnummer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "sverige_personnummer.h"`.

## Quick start

```c
#include "sverige_personnummer.h"

/* A well-formed value passes. */
sverige_personnummer_validate("811218-9876"); /* SVERIGE_PERSONNUMMER_OK */
sverige_personnummer_is_valid("811218-9876"); /* true */

/* A malformed value fails with the rule it broke. */
sverige_personnummer_validate("§11218-9876"); /* SVERIGE_PERSONNUMMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "sverige_personnummer.h"

void example_validate(void) {
    const char *typed = "811218-9876";
    if (sverige_personnummer_validate(typed) == SVERIGE_PERSONNUMMER_OK) {
        /* Accept the value. */
    }
    assert(sverige_personnummer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "sverige_personnummer.h"

static const char *message(sverige_personnummer_result result) {
    switch (result) {
    case SVERIGE_PERSONNUMMER_OK:
        return "";
    case SVERIGE_PERSONNUMMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SVERIGE_PERSONNUMMER_LENGTH:
        return "This number has the wrong number of characters.";
    case SVERIGE_PERSONNUMMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SVERIGE_PERSONNUMMER_DATE:
        return "The date of birth in this number is not a real date.";
    case SVERIGE_PERSONNUMMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(sverige_personnummer_validate("§11218-9876")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "sverige_personnummer.h"

void example_parse(void) {
    sverige_personnummer_value id;
    if (sverige_personnummer_parse("811218-9876", &id) == SVERIGE_PERSONNUMMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "8112189876") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "sverige_personnummer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = sverige_personnummer_compact("811218-9876", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "8112189876") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "sverige_personnummer.h"

void example_many(void) {
    const char *inputs[] = {"811218-9876", "§11218-9876", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (sverige_personnummer_is_valid(inputs[i])) {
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
#include "sverige_personnummer.h"

void example_describe(void) {
    sverige_personnummer_result result = sverige_personnummer_validate("§11218-9876");
    assert(result == SVERIGE_PERSONNUMMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(sverige_personnummer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `811218-9876` | `SVERIGE_PERSONNUMMER_OK` |
| `811228-9874` | `SVERIGE_PERSONNUMMER_OK` |
| `19811228-9874` | `SVERIGE_PERSONNUMMER_OK` |
| `198112289874` | `SVERIGE_PERSONNUMMER_OK` |
| `198102909874` | `SVERIGE_PERSONNUMMER_DATE` |
| `811228-9875` | `SVERIGE_PERSONNUMMER_CHECKSUM` |
| `19810230-9874` | `SVERIGE_PERSONNUMMER_DATE` |
| `811228-987` | `SVERIGE_PERSONNUMMER_LENGTH` |
| `81122x-9874` | `SVERIGE_PERSONNUMMER_CHARACTERS` |
| `811218+9876` | `SVERIGE_PERSONNUMMER_OK` |
| `811278-9873` | `SVERIGE_PERSONNUMMER_OK` |
| `20000229-2399` | `SVERIGE_PERSONNUMMER_OK` |
| `19000229-2399` | `SVERIGE_PERSONNUMMER_DATE` |
| `19811218-9877` | `SVERIGE_PERSONNUMMER_CHECKSUM` |
| `§11218-9876` | `SVERIGE_PERSONNUMMER_CHARACTERS` |

## Format

12 digits in the format CCYYMMDDZZZQ: CCYYMMDD is the date of birth, ZZZ a serial (odd male, even female), and Q a Luhn check digit.

## Validation rules

Ten digits as YYMMDDNNNC, or twelve as YYYYMMDDNNNC, the last a Luhn check over the ten-digit form, and a real date (a day above 60 is a samordningsnummer, the real day plus 60). The "+" that marks someone aged 100 or more is a separator here.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SVERIGE_PERSONNUMMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `81122x-9874` |
| `SVERIGE_PERSONNUMMER_LENGTH` | too few or too many characters once separators are removed | `811228-987` |
| `SVERIGE_PERSONNUMMER_DATE` | the embedded date of birth is not a real calendar date | `198102909874` |
| `SVERIGE_PERSONNUMMER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `811228-9875` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `sverige_personnummer_result sverige_personnummer_validate(const char *value)` | Check a value: `SVERIGE_PERSONNUMMER_OK`, or the kind of the first rule it broke. |
| `bool sverige_personnummer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t sverige_personnummer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `sverige_personnummer_validate_n`, `sverige_personnummer_is_valid_n`, `sverige_personnummer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `sverige_personnummer_result sverige_personnummer_parse(const char *value, sverige_personnummer_value *out)` | Validate and keep the compact form in a `sverige_personnummer_value`. |
| `const char *sverige_personnummer_describe(sverige_personnummer_result result)` | A short description of the rule, which never contains any part of the input. |
| `sverige_personnummer_result` | `SVERIGE_PERSONNUMMER_OK` (0), `SVERIGE_PERSONNUMMER_CHARACTERS`, `SVERIGE_PERSONNUMMER_LENGTH`, `SVERIGE_PERSONNUMMER_CHECKSUM`, `SVERIGE_PERSONNUMMER_DATE`, `SVERIGE_PERSONNUMMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SVERIGE_PERSONNUMMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `sverige_personnummer_` or `SVERIGE_PERSONNUMMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/sverige_personnummer.h`.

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
- **Same as Rust.** Results match the Rust crate `sverige-personnummer` for every input.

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

- [Personal identity number (Sweden)](https://en.wikipedia.org/wiki/Personal_identity_number_(Sweden))
- [Specification](spec/index.md)
- Lily Design System `sverige-personnummer-input` and `sverige-personnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
