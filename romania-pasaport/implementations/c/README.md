# romania-pasaport-with-c

Validate the **National Passport Number** of **Romania** — Paşaport (România) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`romania-pasaport`](https://github.com/publicprojects-io/romania-pasaport/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight characters: positions 1 and 2 are letters [A-Z] and positions 3–8 are digits [0-9].

**Where to find it:** Romanian passport (Paşaport), printed on the data page.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | National Passport Number |
| Native name | Paşaport |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/romania_pasaport.h` and `src/romania_pasaport.c` into your project, or build the static library:

```sh
make            # build/libromania_pasaport.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "romania_pasaport.h"`.

## Quick start

```c
#include "romania_pasaport.h"

/* A well-formed value passes. */
romania_pasaport_validate("AB123456"); /* ROMANIA_PASAPORT_OK */
romania_pasaport_is_valid("AB123456"); /* true */

/* A malformed value fails with the rule it broke. */
romania_pasaport_validate("§B123456"); /* ROMANIA_PASAPORT_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "romania_pasaport.h"

void example_validate(void) {
    const char *typed = "AB123456";
    if (romania_pasaport_validate(typed) == ROMANIA_PASAPORT_OK) {
        /* Accept the value. */
    }
    assert(romania_pasaport_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "romania_pasaport.h"

static const char *message(romania_pasaport_result result) {
    switch (result) {
    case ROMANIA_PASAPORT_OK:
        return "";
    case ROMANIA_PASAPORT_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ROMANIA_PASAPORT_LENGTH:
        return "This number has the wrong number of characters.";
    case ROMANIA_PASAPORT_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ROMANIA_PASAPORT_DATE:
        return "The date of birth in this number is not a real date.";
    case ROMANIA_PASAPORT_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(romania_pasaport_validate("§B123456")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "romania_pasaport.h"

void example_parse(void) {
    romania_pasaport_value id;
    if (romania_pasaport_parse("AB123456", &id) == ROMANIA_PASAPORT_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "AB123456") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "romania_pasaport.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = romania_pasaport_compact("AB123456", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "AB123456") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "romania_pasaport.h"

void example_many(void) {
    const char *inputs[] = {"AB123456", "§B123456", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (romania_pasaport_is_valid(inputs[i])) {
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
#include "romania_pasaport.h"

void example_describe(void) {
    romania_pasaport_result result = romania_pasaport_validate("§B123456");
    assert(result == ROMANIA_PASAPORT_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(romania_pasaport_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB123456` | `ROMANIA_PASAPORT_OK` |
| `AB12345` | `ROMANIA_PASAPORT_LENGTH` |
| `0B123456` | `ROMANIA_PASAPORT_STRUCTURE` |
| `§B123456` | `ROMANIA_PASAPORT_CHARACTERS` |

## Format

8 characters: positions 1-2 [A-Z] and positions 3-8 [0-9].

## Validation rules

Two upper-case letters followed by six digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ROMANIA_PASAPORT_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B123456` |
| `ROMANIA_PASAPORT_LENGTH` | too few or too many characters once separators are removed | `AB12345` |
| `ROMANIA_PASAPORT_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0B123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `romania_pasaport_result romania_pasaport_validate(const char *value)` | Check a value: `ROMANIA_PASAPORT_OK`, or the kind of the first rule it broke. |
| `bool romania_pasaport_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t romania_pasaport_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `romania_pasaport_validate_n`, `romania_pasaport_is_valid_n`, `romania_pasaport_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `romania_pasaport_result romania_pasaport_parse(const char *value, romania_pasaport_value *out)` | Validate and keep the compact form in a `romania_pasaport_value`. |
| `const char *romania_pasaport_describe(romania_pasaport_result result)` | A short description of the rule, which never contains any part of the input. |
| `romania_pasaport_result` | `ROMANIA_PASAPORT_OK` (0), `ROMANIA_PASAPORT_CHARACTERS`, `ROMANIA_PASAPORT_LENGTH`, `ROMANIA_PASAPORT_CHECKSUM`, `ROMANIA_PASAPORT_DATE`, `ROMANIA_PASAPORT_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ROMANIA_PASAPORT_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `romania_pasaport_` or `ROMANIA_PASAPORT_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/romania_pasaport.h`.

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
- **Same as Rust.** Results match the Rust crate `romania-pasaport` for every input.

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

- [Romanian passport](https://en.wikipedia.org/wiki/Romanian_passport)
- [Specification](spec/index.md)
- Lily Design System `romania-pasaport-input` and `romania-pasaport-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
