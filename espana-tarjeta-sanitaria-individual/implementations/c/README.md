# espana-tarjeta-sanitaria-individual-with-c

Validate the **Individual Health Card (TSI)** of **Spain** — Tarjeta Sanitaria Individual (TSI) (España) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`espana-tarjeta-sanitaria-individual`](https://github.com/publicprojects-io/espana-tarjeta-sanitaria-individual/tree/main/implementations/rust): same rules, same results.

## Introduction

Individual health card issued by the autonomous regional health administrations and INGESA, linked to the unique CIP-SNS code (Código de Identificación Personal del Sistema Nacional de Salud) and valid throughout Spain's National Health System.

**Where to find it:** Plastic Tarjeta Sanitaria Individual card issued by the regional health service, prescriptions, hospital identity bands, and the Mi Carpeta Ciudadana portal.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Individual Health Card (TSI) |
| Native name | Tarjeta Sanitaria Individual (TSI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/espana_tarjeta_sanitaria_individual.h` and `src/espana_tarjeta_sanitaria_individual.c` into your project, or build the static library:

```sh
make            # build/libespana_tarjeta_sanitaria_individual.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "espana_tarjeta_sanitaria_individual.h"`.

## Quick start

```c
#include "espana_tarjeta_sanitaria_individual.h"

/* A well-formed value passes. */
espana_tarjeta_sanitaria_individual_validate("BBBB12345678"); /* ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK */
espana_tarjeta_sanitaria_individual_is_valid("BBBB12345678"); /* true */

/* A malformed value fails with the rule it broke. */
espana_tarjeta_sanitaria_individual_validate("§BBB12345678"); /* ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "espana_tarjeta_sanitaria_individual.h"

void example_validate(void) {
    const char *typed = "BBBB12345678";
    if (espana_tarjeta_sanitaria_individual_validate(typed) == ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK) {
        /* Accept the value. */
    }
    assert(espana_tarjeta_sanitaria_individual_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "espana_tarjeta_sanitaria_individual.h"

static const char *message(espana_tarjeta_sanitaria_individual_result result) {
    switch (result) {
    case ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK:
        return "";
    case ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH:
        return "This number has the wrong number of characters.";
    case ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ESPANA_TARJETA_SANITARIA_INDIVIDUAL_DATE:
        return "The date of birth in this number is not a real date.";
    case ESPANA_TARJETA_SANITARIA_INDIVIDUAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(espana_tarjeta_sanitaria_individual_validate("§BBB12345678")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "espana_tarjeta_sanitaria_individual.h"

void example_parse(void) {
    espana_tarjeta_sanitaria_individual_value id;
    if (espana_tarjeta_sanitaria_individual_parse("BBBB12345678", &id) == ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "BBBB12345678") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "espana_tarjeta_sanitaria_individual.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = espana_tarjeta_sanitaria_individual_compact("BBBB12345678", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "BBBB12345678") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "espana_tarjeta_sanitaria_individual.h"

void example_many(void) {
    const char *inputs[] = {"BBBB12345678", "§BBB12345678", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (espana_tarjeta_sanitaria_individual_is_valid(inputs[i])) {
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
#include "espana_tarjeta_sanitaria_individual.h"

void example_describe(void) {
    espana_tarjeta_sanitaria_individual_result result = espana_tarjeta_sanitaria_individual_validate("§BBB12345678");
    assert(result == ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(espana_tarjeta_sanitaria_individual_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `BBBB12345678` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK` |
| `00000000000000000000` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH` |
| `§BBB12345678` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS` |

## Format

8 to 16 uppercase alphanumeric characters (regional codes vary in length; the national CIP-SNS code is 16 characters).

## Validation rules

Upper-case letters and digits. Each regional health service issues its own layout (the national CIP-SNS code is sixteen characters; regional codes are shorter), and no common check is published, so only the characters and a length of 8 to 16 are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§BBB12345678` |
| `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH` | too few or too many characters once separators are removed | `00000000000000000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `espana_tarjeta_sanitaria_individual_result espana_tarjeta_sanitaria_individual_validate(const char *value)` | Check a value: `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK`, or the kind of the first rule it broke. |
| `bool espana_tarjeta_sanitaria_individual_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t espana_tarjeta_sanitaria_individual_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `espana_tarjeta_sanitaria_individual_validate_n`, `espana_tarjeta_sanitaria_individual_is_valid_n`, `espana_tarjeta_sanitaria_individual_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `espana_tarjeta_sanitaria_individual_result espana_tarjeta_sanitaria_individual_parse(const char *value, espana_tarjeta_sanitaria_individual_value *out)` | Validate and keep the compact form in a `espana_tarjeta_sanitaria_individual_value`. |
| `const char *espana_tarjeta_sanitaria_individual_describe(espana_tarjeta_sanitaria_individual_result result)` | A short description of the rule, which never contains any part of the input. |
| `espana_tarjeta_sanitaria_individual_result` | `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_OK` (0), `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS`, `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_LENGTH`, `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHECKSUM`, `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_DATE`, `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `espana_tarjeta_sanitaria_individual_` or `ESPANA_TARJETA_SANITARIA_INDIVIDUAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/espana_tarjeta_sanitaria_individual.h`.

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
- **Same as Rust.** Results match the Rust crate `espana-tarjeta-sanitaria-individual` for every input.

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

- [Tarjeta sanitaria individual](https://es.wikipedia.org/wiki/Tarjeta_sanitaria_individual)
- [Specification](spec/index.md)
- Lily Design System `espana-tarjeta-sanitaria-individual-input` and `espana-tarjeta-sanitaria-individual-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
