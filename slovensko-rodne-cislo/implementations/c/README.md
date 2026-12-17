# slovensko-rodne-cislo-with-c

Validate the **Birth Number / Personal Number** of **Slovakia** — Rodné číslo (RČ) (Slovensko) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`slovensko-rodne-cislo`](https://github.com/publicprojects-io/slovensko-rodne-cislo/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten-digit code in the form YYMMDDCCCX: the first six digits are the date of birth (with month offset of +50 for women, so MM is 01–12 for men and 51–62 for women), CCC is a serial number distinguishing persons born on the same date, and X is a check digit such that the entire number is divisible by 11.

**Where to find it:** Birth certificate (rodný list), national ID card (občiansky preukaz), driving licence, and other personal documents.

| | |
|---|---|
| Country | Slovakia (Slovensko), ISO 3166 code `SK` |
| Identifier | Birth Number / Personal Number |
| Native name | Rodné číslo (RČ) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/slovensko_rodne_cislo.h` and `src/slovensko_rodne_cislo.c` into your project, or build the static library:

```sh
make            # build/libslovensko_rodne_cislo.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "slovensko_rodne_cislo.h"`.

## Quick start

```c
#include "slovensko_rodne_cislo.h"

/* A well-formed value passes. */
slovensko_rodne_cislo_validate("736028/5163"); /* SLOVENSKO_RODNE_CISLO_OK */
slovensko_rodne_cislo_is_valid("736028/5163"); /* true */

/* A malformed value fails with the rule it broke. */
slovensko_rodne_cislo_validate("§36028/5163"); /* SLOVENSKO_RODNE_CISLO_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "slovensko_rodne_cislo.h"

void example_validate(void) {
    const char *typed = "736028/5163";
    if (slovensko_rodne_cislo_validate(typed) == SLOVENSKO_RODNE_CISLO_OK) {
        /* Accept the value. */
    }
    assert(slovensko_rodne_cislo_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "slovensko_rodne_cislo.h"

static const char *message(slovensko_rodne_cislo_result result) {
    switch (result) {
    case SLOVENSKO_RODNE_CISLO_OK:
        return "";
    case SLOVENSKO_RODNE_CISLO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SLOVENSKO_RODNE_CISLO_LENGTH:
        return "This number has the wrong number of characters.";
    case SLOVENSKO_RODNE_CISLO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SLOVENSKO_RODNE_CISLO_DATE:
        return "The date of birth in this number is not a real date.";
    case SLOVENSKO_RODNE_CISLO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(slovensko_rodne_cislo_validate("§36028/5163")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "slovensko_rodne_cislo.h"

void example_parse(void) {
    slovensko_rodne_cislo_value id;
    if (slovensko_rodne_cislo_parse("736028/5163", &id) == SLOVENSKO_RODNE_CISLO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "7360285163") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "slovensko_rodne_cislo.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = slovensko_rodne_cislo_compact("736028/5163", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "7360285163") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "slovensko_rodne_cislo.h"

void example_many(void) {
    const char *inputs[] = {"736028/5163", "§36028/5163", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (slovensko_rodne_cislo_is_valid(inputs[i])) {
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
#include "slovensko_rodne_cislo.h"

void example_describe(void) {
    slovensko_rodne_cislo_result result = slovensko_rodne_cislo_validate("§36028/5163");
    assert(result == SLOVENSKO_RODNE_CISLO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(slovensko_rodne_cislo_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `736028/5163` | `SLOVENSKO_RODNE_CISLO_OK` |
| `710319/2745` | `SLOVENSKO_RODNE_CISLO_OK` |
| `535319/123` | `SLOVENSKO_RODNE_CISLO_OK` |
| `710319/2746` | `SLOVENSKO_RODNE_CISLO_CHECKSUM` |
| `711319/2745` | `SLOVENSKO_RODNE_CISLO_DATE` |
| `710319/123` | `SLOVENSKO_RODNE_CISLO_STRUCTURE` |
| `71031927` | `SLOVENSKO_RODNE_CISLO_LENGTH` |
| `530101/123` | `SLOVENSKO_RODNE_CISLO_OK` |
| `540101/123` | `SLOVENSKO_RODNE_CISLO_STRUCTURE` |
| `047101/0012` | `SLOVENSKO_RODNE_CISLO_OK` |
| `800101/0040` | `SLOVENSKO_RODNE_CISLO_OK` |
| `010229/0016` | `SLOVENSKO_RODNE_CISLO_DATE` |
| `736028/5164` | `SLOVENSKO_RODNE_CISLO_CHECKSUM` |
| `§36028/5163` | `SLOVENSKO_RODNE_CISLO_CHARACTERS` |

## Format

10 digits in the form YYMMDDCCCX where MM is 01-12 for males and 51-62 for females; X is a check digit and the whole number is divisible by 11.

## Validation rules

YYMMDD/SSSC: nine digits for someone born before 1954 (no check), or ten with the whole number divisible by 11 (a check of 0 stands for a remainder of 10 in the first nine, used up to 1985). The month carries the sex (+50 for women) and, from 2004, +20 when the serials of a day ran out.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SLOVENSKO_RODNE_CISLO_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§36028/5163` |
| `SLOVENSKO_RODNE_CISLO_LENGTH` | too few or too many characters once separators are removed | `71031927` |
| `SLOVENSKO_RODNE_CISLO_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `710319/123` |
| `SLOVENSKO_RODNE_CISLO_DATE` | the embedded date of birth is not a real calendar date | `711319/2745` |
| `SLOVENSKO_RODNE_CISLO_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `710319/2746` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `slovensko_rodne_cislo_result slovensko_rodne_cislo_validate(const char *value)` | Check a value: `SLOVENSKO_RODNE_CISLO_OK`, or the kind of the first rule it broke. |
| `bool slovensko_rodne_cislo_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t slovensko_rodne_cislo_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `slovensko_rodne_cislo_validate_n`, `slovensko_rodne_cislo_is_valid_n`, `slovensko_rodne_cislo_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `slovensko_rodne_cislo_result slovensko_rodne_cislo_parse(const char *value, slovensko_rodne_cislo_value *out)` | Validate and keep the compact form in a `slovensko_rodne_cislo_value`. |
| `const char *slovensko_rodne_cislo_describe(slovensko_rodne_cislo_result result)` | A short description of the rule, which never contains any part of the input. |
| `slovensko_rodne_cislo_result` | `SLOVENSKO_RODNE_CISLO_OK` (0), `SLOVENSKO_RODNE_CISLO_CHARACTERS`, `SLOVENSKO_RODNE_CISLO_LENGTH`, `SLOVENSKO_RODNE_CISLO_CHECKSUM`, `SLOVENSKO_RODNE_CISLO_DATE`, `SLOVENSKO_RODNE_CISLO_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SLOVENSKO_RODNE_CISLO_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `slovensko_rodne_cislo_` or `SLOVENSKO_RODNE_CISLO_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/slovensko_rodne_cislo.h`.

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
- **Same as Rust.** Results match the Rust crate `slovensko-rodne-cislo` for every input.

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

- [National identification number — Slovakia](https://en.wikipedia.org/wiki/National_identification_number#Slovakia)
- [Specification](spec/index.md)
- Lily Design System `slovensko-rodne-cislo-input` and `slovensko-rodne-cislo-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
