# colombia-cedula-de-ciudadania-with-c

Validate the **Citizenship Card Number** of **Colombia** — Cédula de Ciudadanía (Colombia) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`colombia-cedula-de-ciudadania`](https://github.com/publicprojects-io/colombia-cedula-de-ciudadania/tree/main/implementations/rust): same rules, same results.

## Introduction

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

**Where to find it:** Printed on the Cédula de Ciudadanía issued by the Registraduría Nacional del Estado Civil, and asked for by EPS health-insurance providers, banks and government services.

| | |
|---|---|
| Country | Colombia, ISO 3166 code `CO` |
| Identifier | Citizenship Card Number |
| Native name | Cédula de Ciudadanía |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/colombia_cedula_de_ciudadania.h` and `src/colombia_cedula_de_ciudadania.c` into your project, or build the static library:

```sh
make            # build/libcolombia_cedula_de_ciudadania.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "colombia_cedula_de_ciudadania.h"`.

## Quick start

```c
#include "colombia_cedula_de_ciudadania.h"

/* A well-formed value passes. */
colombia_cedula_de_ciudadania_validate("1.020.304.050"); /* COLOMBIA_CEDULA_DE_CIUDADANIA_OK */
colombia_cedula_de_ciudadania_is_valid("1.020.304.050"); /* true */

/* A malformed value fails with the rule it broke. */
colombia_cedula_de_ciudadania_validate("§.020.304.050"); /* COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "colombia_cedula_de_ciudadania.h"

void example_validate(void) {
    const char *typed = "1.020.304.050";
    if (colombia_cedula_de_ciudadania_validate(typed) == COLOMBIA_CEDULA_DE_CIUDADANIA_OK) {
        /* Accept the value. */
    }
    assert(colombia_cedula_de_ciudadania_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "colombia_cedula_de_ciudadania.h"

static const char *message(colombia_cedula_de_ciudadania_result result) {
    switch (result) {
    case COLOMBIA_CEDULA_DE_CIUDADANIA_OK:
        return "";
    case COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH:
        return "This number has the wrong number of characters.";
    case COLOMBIA_CEDULA_DE_CIUDADANIA_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case COLOMBIA_CEDULA_DE_CIUDADANIA_DATE:
        return "The date of birth in this number is not a real date.";
    case COLOMBIA_CEDULA_DE_CIUDADANIA_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(colombia_cedula_de_ciudadania_validate("§.020.304.050")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "colombia_cedula_de_ciudadania.h"

void example_parse(void) {
    colombia_cedula_de_ciudadania_value id;
    if (colombia_cedula_de_ciudadania_parse("1.020.304.050", &id) == COLOMBIA_CEDULA_DE_CIUDADANIA_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1020304050") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "colombia_cedula_de_ciudadania.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = colombia_cedula_de_ciudadania_compact("1.020.304.050", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1020304050") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "colombia_cedula_de_ciudadania.h"

void example_many(void) {
    const char *inputs[] = {"1.020.304.050", "§.020.304.050", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (colombia_cedula_de_ciudadania_is_valid(inputs[i])) {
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
#include "colombia_cedula_de_ciudadania.h"

void example_describe(void) {
    colombia_cedula_de_ciudadania_result result = colombia_cedula_de_ciudadania_validate("§.020.304.050");
    assert(result == COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(colombia_cedula_de_ciudadania_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1.020.304.050` | `COLOMBIA_CEDULA_DE_CIUDADANIA_OK` |
| `10203040500` | `COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH` |
| `§.020.304.050` | `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS` |

## Format

Six to ten digits, usually written with dots as thousands separators (1.020.304.050). Newer cards carry the ten-digit Número Único de Identificación Personal (NUIP). There is no check digit.

## Validation rules

Six to ten digits, usually written with dots as thousands separators. There is no check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§.020.304.050` |
| `COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH` | too few or too many characters once separators are removed | `10203040500` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `colombia_cedula_de_ciudadania_result colombia_cedula_de_ciudadania_validate(const char *value)` | Check a value: `COLOMBIA_CEDULA_DE_CIUDADANIA_OK`, or the kind of the first rule it broke. |
| `bool colombia_cedula_de_ciudadania_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t colombia_cedula_de_ciudadania_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `colombia_cedula_de_ciudadania_validate_n`, `colombia_cedula_de_ciudadania_is_valid_n`, `colombia_cedula_de_ciudadania_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `colombia_cedula_de_ciudadania_result colombia_cedula_de_ciudadania_parse(const char *value, colombia_cedula_de_ciudadania_value *out)` | Validate and keep the compact form in a `colombia_cedula_de_ciudadania_value`. |
| `const char *colombia_cedula_de_ciudadania_describe(colombia_cedula_de_ciudadania_result result)` | A short description of the rule, which never contains any part of the input. |
| `colombia_cedula_de_ciudadania_result` | `COLOMBIA_CEDULA_DE_CIUDADANIA_OK` (0), `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS`, `COLOMBIA_CEDULA_DE_CIUDADANIA_LENGTH`, `COLOMBIA_CEDULA_DE_CIUDADANIA_CHECKSUM`, `COLOMBIA_CEDULA_DE_CIUDADANIA_DATE`, `COLOMBIA_CEDULA_DE_CIUDADANIA_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `COLOMBIA_CEDULA_DE_CIUDADANIA_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `colombia_cedula_de_ciudadania_` or `COLOMBIA_CEDULA_DE_CIUDADANIA_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/colombia_cedula_de_ciudadania.h`.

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
- **Same as Rust.** Results match the Rust crate `colombia-cedula-de-ciudadania` for every input.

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

- [Colombian identity card](https://en.wikipedia.org/wiki/Colombian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `colombia-cedula-de-ciudadania-input` and `colombia-cedula-de-ciudadania-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
