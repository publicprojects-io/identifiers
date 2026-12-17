# ecuador-cedula-de-identidad-with-c

Validate the **Identity Card Number** of **Ecuador** — Cédula de Identidad (Ecuador) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`ecuador-cedula-de-identidad`](https://github.com/publicprojects-io/ecuador-cedula-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

**Where to find it:** Printed on the Cédula de Identidad issued by the Registro Civil, and asked for by the IESS social-security institute, banks and government services.

| | |
|---|---|
| Country | Ecuador, ISO 3166 code `EC` |
| Identifier | Identity Card Number |
| Native name | Cédula de Identidad |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/ecuador_cedula_de_identidad.h` and `src/ecuador_cedula_de_identidad.c` into your project, or build the static library:

```sh
make            # build/libecuador_cedula_de_identidad.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "ecuador_cedula_de_identidad.h"`.

## Quick start

```c
#include "ecuador_cedula_de_identidad.h"

/* A well-formed value passes. */
ecuador_cedula_de_identidad_validate("1710034065"); /* ECUADOR_CEDULA_DE_IDENTIDAD_OK */
ecuador_cedula_de_identidad_is_valid("1710034065"); /* true */

/* A malformed value fails with the rule it broke. */
ecuador_cedula_de_identidad_validate("§710034065"); /* ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "ecuador_cedula_de_identidad.h"

void example_validate(void) {
    const char *typed = "1710034065";
    if (ecuador_cedula_de_identidad_validate(typed) == ECUADOR_CEDULA_DE_IDENTIDAD_OK) {
        /* Accept the value. */
    }
    assert(ecuador_cedula_de_identidad_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "ecuador_cedula_de_identidad.h"

static const char *message(ecuador_cedula_de_identidad_result result) {
    switch (result) {
    case ECUADOR_CEDULA_DE_IDENTIDAD_OK:
        return "";
    case ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH:
        return "This number has the wrong number of characters.";
    case ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ECUADOR_CEDULA_DE_IDENTIDAD_DATE:
        return "The date of birth in this number is not a real date.";
    case ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(ecuador_cedula_de_identidad_validate("§710034065")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "ecuador_cedula_de_identidad.h"

void example_parse(void) {
    ecuador_cedula_de_identidad_value id;
    if (ecuador_cedula_de_identidad_parse("1710034065", &id) == ECUADOR_CEDULA_DE_IDENTIDAD_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1710034065") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "ecuador_cedula_de_identidad.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = ecuador_cedula_de_identidad_compact("1710034065", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1710034065") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "ecuador_cedula_de_identidad.h"

void example_many(void) {
    const char *inputs[] = {"1710034065", "§710034065", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (ecuador_cedula_de_identidad_is_valid(inputs[i])) {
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
#include "ecuador_cedula_de_identidad.h"

void example_describe(void) {
    ecuador_cedula_de_identidad_result result = ecuador_cedula_de_identidad_validate("§710034065");
    assert(result == ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(ecuador_cedula_de_identidad_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1710034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_OK` |
| `1710034066` | `ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM` |
| `9910034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `1760034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `171003406` | `ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH` |
| `171003406x` | `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` |
| `3010034068` | `ECUADOR_CEDULA_DE_IDENTIDAD_OK` |
| `2510034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` |
| `§710034065` | `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` |

## Format

Ten digits: a two-digit province code (01 to 24, or 30 for those born abroad), a third digit below 6 for a natural person, six more digits, and a check digit. The first nine digits are multiplied alternately by 2 and 1 (starting with 2), subtracting 9 from any product above 9, and the check digit brings the sum to the next multiple of 10.

## Validation rules

Ten digits: a province 01 to 24 or 30, a third digit under 6, and a check from weights 2 1 2 1 2 1 2 1 2 (a product over 9 loses 9) bringing the sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `171003406x` |
| `ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH` | too few or too many characters once separators are removed | `171003406` |
| `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `9910034065` |
| `ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1710034066` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_validate(const char *value)` | Check a value: `ECUADOR_CEDULA_DE_IDENTIDAD_OK`, or the kind of the first rule it broke. |
| `bool ecuador_cedula_de_identidad_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t ecuador_cedula_de_identidad_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `ecuador_cedula_de_identidad_validate_n`, `ecuador_cedula_de_identidad_is_valid_n`, `ecuador_cedula_de_identidad_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `ecuador_cedula_de_identidad_result ecuador_cedula_de_identidad_parse(const char *value, ecuador_cedula_de_identidad_value *out)` | Validate and keep the compact form in a `ecuador_cedula_de_identidad_value`. |
| `const char *ecuador_cedula_de_identidad_describe(ecuador_cedula_de_identidad_result result)` | A short description of the rule, which never contains any part of the input. |
| `ecuador_cedula_de_identidad_result` | `ECUADOR_CEDULA_DE_IDENTIDAD_OK` (0), `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS`, `ECUADOR_CEDULA_DE_IDENTIDAD_LENGTH`, `ECUADOR_CEDULA_DE_IDENTIDAD_CHECKSUM`, `ECUADOR_CEDULA_DE_IDENTIDAD_DATE`, `ECUADOR_CEDULA_DE_IDENTIDAD_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ECUADOR_CEDULA_DE_IDENTIDAD_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `ecuador_cedula_de_identidad_` or `ECUADOR_CEDULA_DE_IDENTIDAD_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/ecuador_cedula_de_identidad.h`.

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
- **Same as Rust.** Results match the Rust crate `ecuador-cedula-de-identidad` for every input.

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

- [Cédula de identidad](https://en.wikipedia.org/wiki/C%C3%A9dula_de_identidad)
- [Specification](spec/index.md)
- Lily Design System `ecuador-cedula-de-identidad-input` and `ecuador-cedula-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
