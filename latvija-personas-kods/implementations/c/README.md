# latvija-personas-kods-with-c

Validate the **Personal Code** of **Latvia** — Personas kods (Latvija) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`latvija-personas-kods`](https://github.com/publicprojects-io/latvija-personas-kods/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form DDMMYY-CZZZZ: the first six are the date of birth, C is the century sign (0 for 19th century, 1 for 20th, 2 for 21st), ZZZZ is a serial number, and the last digit is a check digit.

**Where to find it:** Latvian eID card, passport, driving licence, and the official Latvija.lv portal.

| | |
|---|---|
| Country | Latvia (Latvija), ISO 3166 code `LV` |
| Identifier | Personal Code |
| Native name | Personas kods |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/latvija_personas_kods.h` and `src/latvija_personas_kods.c` into your project, or build the static library:

```sh
make            # build/liblatvija_personas_kods.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "latvija_personas_kods.h"`.

## Quick start

```c
#include "latvija_personas_kods.h"

/* A well-formed value passes. */
latvija_personas_kods_validate("161175-19997"); /* LATVIJA_PERSONAS_KODS_OK */
latvija_personas_kods_is_valid("161175-19997"); /* true */

/* A malformed value fails with the rule it broke. */
latvija_personas_kods_validate("§61175-19997"); /* LATVIJA_PERSONAS_KODS_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "latvija_personas_kods.h"

void example_validate(void) {
    const char *typed = "161175-19997";
    if (latvija_personas_kods_validate(typed) == LATVIJA_PERSONAS_KODS_OK) {
        /* Accept the value. */
    }
    assert(latvija_personas_kods_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "latvija_personas_kods.h"

static const char *message(latvija_personas_kods_result result) {
    switch (result) {
    case LATVIJA_PERSONAS_KODS_OK:
        return "";
    case LATVIJA_PERSONAS_KODS_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case LATVIJA_PERSONAS_KODS_LENGTH:
        return "This number has the wrong number of characters.";
    case LATVIJA_PERSONAS_KODS_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case LATVIJA_PERSONAS_KODS_DATE:
        return "The date of birth in this number is not a real date.";
    case LATVIJA_PERSONAS_KODS_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(latvija_personas_kods_validate("§61175-19997")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "latvija_personas_kods.h"

void example_parse(void) {
    latvija_personas_kods_value id;
    if (latvija_personas_kods_parse("161175-19997", &id) == LATVIJA_PERSONAS_KODS_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "16117519997") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "latvija_personas_kods.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = latvija_personas_kods_compact("161175-19997", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "16117519997") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "latvija_personas_kods.h"

void example_many(void) {
    const char *inputs[] = {"161175-19997", "§61175-19997", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (latvija_personas_kods_is_valid(inputs[i])) {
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
#include "latvija_personas_kods.h"

void example_describe(void) {
    latvija_personas_kods_result result = latvija_personas_kods_validate("§61175-19997");
    assert(result == LATVIJA_PERSONAS_KODS_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(latvija_personas_kods_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `161175-19997` | `LATVIJA_PERSONAS_KODS_OK` |
| `32123456789` | `LATVIJA_PERSONAS_KODS_OK` |
| `161175-19998` | `LATVIJA_PERSONAS_KODS_CHECKSUM` |
| `311175-19997` | `LATVIJA_PERSONAS_KODS_DATE` |
| `161175-39997` | `LATVIJA_PERSONAS_KODS_STRUCTURE` |
| `161175-1999` | `LATVIJA_PERSONAS_KODS_LENGTH` |
| `161175-1999x` | `LATVIJA_PERSONAS_KODS_CHARACTERS` |
| `32009999999` | `LATVIJA_PERSONAS_KODS_OK` |
| `290200-20017` | `LATVIJA_PERSONAS_KODS_OK` |
| `290200-00017` | `LATVIJA_PERSONAS_KODS_DATE` |
| `§61175-19997` | `LATVIJA_PERSONAS_KODS_CHARACTERS` |

## Format

11 digits in the form DDMMYY-CZZZZ where the first 6 are the date of birth (DDMMYY) and C encodes the century (0 = 19th, 1 = 20th, 2 = 21st).

## Validation rules

Eleven digits. A code beginning 32 (issued since July 2017) carries no date or check. An older code is DDMMYY, a century digit (0 for the 1800s, 1 for the 1900s, 2 for the 2000s), a serial, and a check digit equal to (1101 minus the weighted sum 1 6 3 7 9 10 5 8 4 2 over the first ten digits) modulo 11 modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LATVIJA_PERSONAS_KODS_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `161175-1999x` |
| `LATVIJA_PERSONAS_KODS_LENGTH` | too few or too many characters once separators are removed | `161175-1999` |
| `LATVIJA_PERSONAS_KODS_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `161175-39997` |
| `LATVIJA_PERSONAS_KODS_DATE` | the embedded date of birth is not a real calendar date | `311175-19997` |
| `LATVIJA_PERSONAS_KODS_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `161175-19998` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `latvija_personas_kods_result latvija_personas_kods_validate(const char *value)` | Check a value: `LATVIJA_PERSONAS_KODS_OK`, or the kind of the first rule it broke. |
| `bool latvija_personas_kods_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t latvija_personas_kods_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `latvija_personas_kods_validate_n`, `latvija_personas_kods_is_valid_n`, `latvija_personas_kods_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `latvija_personas_kods_result latvija_personas_kods_parse(const char *value, latvija_personas_kods_value *out)` | Validate and keep the compact form in a `latvija_personas_kods_value`. |
| `const char *latvija_personas_kods_describe(latvija_personas_kods_result result)` | A short description of the rule, which never contains any part of the input. |
| `latvija_personas_kods_result` | `LATVIJA_PERSONAS_KODS_OK` (0), `LATVIJA_PERSONAS_KODS_CHARACTERS`, `LATVIJA_PERSONAS_KODS_LENGTH`, `LATVIJA_PERSONAS_KODS_CHECKSUM`, `LATVIJA_PERSONAS_KODS_DATE`, `LATVIJA_PERSONAS_KODS_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `LATVIJA_PERSONAS_KODS_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `latvija_personas_kods_` or `LATVIJA_PERSONAS_KODS_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/latvija_personas_kods.h`.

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
- **Same as Rust.** Results match the Rust crate `latvija-personas-kods` for every input.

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

- [National identification number — Latvia](https://en.wikipedia.org/wiki/National_identification_number#Latvia)
- [Specification](spec/index.md)
- Lily Design System `latvija-personas-kods-input` and `latvija-personas-kods-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
