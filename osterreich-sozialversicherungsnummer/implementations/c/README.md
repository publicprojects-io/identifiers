# osterreich-sozialversicherungsnummer-with-c

Validate the **Social Insurance Number (SVNR)** of **Austria** — Sozialversicherungsnummer (SVNR) (Österreich) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`osterreich-sozialversicherungsnummer`](https://github.com/publicprojects-io/osterreich-sozialversicherungsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

**Where to find it:** Printed on the e-card (the Austrian health-insurance chip card) and required for every statutory health-insurance (Sozialversicherung), pension, and employment record.

| | |
|---|---|
| Country | Austria (Österreich), ISO 3166 code `AT` |
| Identifier | Social Insurance Number (SVNR) |
| Native name | Sozialversicherungsnummer (SVNR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/osterreich_sozialversicherungsnummer.h` and `src/osterreich_sozialversicherungsnummer.c` into your project, or build the static library:

```sh
make            # build/libosterreich_sozialversicherungsnummer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "osterreich_sozialversicherungsnummer.h"`.

## Quick start

```c
#include "osterreich_sozialversicherungsnummer.h"

/* A well-formed value passes. */
osterreich_sozialversicherungsnummer_validate("1237 010180"); /* OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK */
osterreich_sozialversicherungsnummer_is_valid("1237 010180"); /* true */

/* A malformed value fails with the rule it broke. */
osterreich_sozialversicherungsnummer_validate("§237 010180"); /* OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "osterreich_sozialversicherungsnummer.h"

void example_validate(void) {
    const char *typed = "1237 010180";
    if (osterreich_sozialversicherungsnummer_validate(typed) == OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK) {
        /* Accept the value. */
    }
    assert(osterreich_sozialversicherungsnummer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "osterreich_sozialversicherungsnummer.h"

static const char *message(osterreich_sozialversicherungsnummer_result result) {
    switch (result) {
    case OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK:
        return "";
    case OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case OSTERREICH_SOZIALVERSICHERUNGSNUMMER_LENGTH:
        return "This number has the wrong number of characters.";
    case OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case OSTERREICH_SOZIALVERSICHERUNGSNUMMER_DATE:
        return "The date of birth in this number is not a real date.";
    case OSTERREICH_SOZIALVERSICHERUNGSNUMMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(osterreich_sozialversicherungsnummer_validate("§237 010180")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "osterreich_sozialversicherungsnummer.h"

void example_parse(void) {
    osterreich_sozialversicherungsnummer_value id;
    if (osterreich_sozialversicherungsnummer_parse("1237 010180", &id) == OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1237010180") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "osterreich_sozialversicherungsnummer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = osterreich_sozialversicherungsnummer_compact("1237 010180", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1237010180") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "osterreich_sozialversicherungsnummer.h"

void example_many(void) {
    const char *inputs[] = {"1237 010180", "§237 010180", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (osterreich_sozialversicherungsnummer_is_valid(inputs[i])) {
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
#include "osterreich_sozialversicherungsnummer.h"

void example_describe(void) {
    osterreich_sozialversicherungsnummer_result result = osterreich_sozialversicherungsnummer_validate("§237 010180");
    assert(result == OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(osterreich_sozialversicherungsnummer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1237 010180` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK` |
| `1238 010180` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHECKSUM` |
| `1237 320180` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_DATE` |
| `1237 01018` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_LENGTH` |
| `0237010180` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_STRUCTURE` |
| `§237 010180` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS` |

## Format

Ten digits, displayed as NNNN DDMMYY. The first three digits are a serial number (the first not zero) followed by a Modulus-11 check digit as the fourth digit; the remaining six digits encode date of birth (DDMMYY). If the Modulus-11 remainder is 10, the serial number is incremented by one and the check digit recalculated.

## Validation rules

Ten digits: a three-digit serial (the first not zero), a check digit, and the date of birth DDMMYY. The check is the sum of the other nine digits times 3 7 9 5 8 4 2 1 6 modulo 11; a remainder of 10 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§237 010180` |
| `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_LENGTH` | too few or too many characters once separators are removed | `1237 01018` |
| `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0237010180` |
| `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_DATE` | the embedded date of birth is not a real calendar date | `1237 320180` |
| `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1238 010180` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `osterreich_sozialversicherungsnummer_result osterreich_sozialversicherungsnummer_validate(const char *value)` | Check a value: `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK`, or the kind of the first rule it broke. |
| `bool osterreich_sozialversicherungsnummer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t osterreich_sozialversicherungsnummer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `osterreich_sozialversicherungsnummer_validate_n`, `osterreich_sozialversicherungsnummer_is_valid_n`, `osterreich_sozialversicherungsnummer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `osterreich_sozialversicherungsnummer_result osterreich_sozialversicherungsnummer_parse(const char *value, osterreich_sozialversicherungsnummer_value *out)` | Validate and keep the compact form in a `osterreich_sozialversicherungsnummer_value`. |
| `const char *osterreich_sozialversicherungsnummer_describe(osterreich_sozialversicherungsnummer_result result)` | A short description of the rule, which never contains any part of the input. |
| `osterreich_sozialversicherungsnummer_result` | `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_OK` (0), `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS`, `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_LENGTH`, `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHECKSUM`, `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_DATE`, `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `osterreich_sozialversicherungsnummer_` or `OSTERREICH_SOZIALVERSICHERUNGSNUMMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/osterreich_sozialversicherungsnummer.h`.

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
- **Same as Rust.** Results match the Rust crate `osterreich-sozialversicherungsnummer` for every input.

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

- [Sozialversicherungsnummer](https://de.wikipedia.org/wiki/Sozialversicherungsnummer)
- [Specification](spec/index.md)
- Lily Design System `osterreich-sozialversicherungsnummer-input` and `osterreich-sozialversicherungsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
