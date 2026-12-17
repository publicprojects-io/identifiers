# guatemala-codigo-unico-de-identificacion-with-c

Validate the **Unique Identification Code (CUI)** of **Guatemala** — Código Único de Identificación (CUI) (Guatemala) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`guatemala-codigo-unico-de-identificacion`](https://github.com/publicprojects-io/guatemala-codigo-unico-de-identificacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

**Where to find it:** Printed on the front of the Documento Personal de Identificación (DPI) issued by RENAP, and given at birth registration.

| | |
|---|---|
| Country | Guatemala, ISO 3166 code `GT` |
| Identifier | Unique Identification Code (CUI) |
| Native name | Código Único de Identificación (CUI) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/guatemala_codigo_unico_de_identificacion.h` and `src/guatemala_codigo_unico_de_identificacion.c` into your project, or build the static library:

```sh
make            # build/libguatemala_codigo_unico_de_identificacion.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "guatemala_codigo_unico_de_identificacion.h"`.

## Quick start

```c
#include "guatemala_codigo_unico_de_identificacion.h"

/* A well-formed value passes. */
guatemala_codigo_unico_de_identificacion_validate("2643 13860 0101"); /* GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK */
guatemala_codigo_unico_de_identificacion_is_valid("2643 13860 0101"); /* true */

/* A malformed value fails with the rule it broke. */
guatemala_codigo_unico_de_identificacion_validate("§643 13860 0101"); /* GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "guatemala_codigo_unico_de_identificacion.h"

void example_validate(void) {
    const char *typed = "2643 13860 0101";
    if (guatemala_codigo_unico_de_identificacion_validate(typed) == GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK) {
        /* Accept the value. */
    }
    assert(guatemala_codigo_unico_de_identificacion_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "guatemala_codigo_unico_de_identificacion.h"

static const char *message(guatemala_codigo_unico_de_identificacion_result result) {
    switch (result) {
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK:
        return "";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH:
        return "This number has the wrong number of characters.";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_DATE:
        return "The date of birth in this number is not a real date.";
    case GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(guatemala_codigo_unico_de_identificacion_validate("§643 13860 0101")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "guatemala_codigo_unico_de_identificacion.h"

void example_parse(void) {
    guatemala_codigo_unico_de_identificacion_value id;
    if (guatemala_codigo_unico_de_identificacion_parse("2643 13860 0101", &id) == GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "2643138600101") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "guatemala_codigo_unico_de_identificacion.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = guatemala_codigo_unico_de_identificacion_compact("2643 13860 0101", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "2643138600101") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "guatemala_codigo_unico_de_identificacion.h"

void example_many(void) {
    const char *inputs[] = {"2643 13860 0101", "§643 13860 0101", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (guatemala_codigo_unico_de_identificacion_is_valid(inputs[i])) {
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
#include "guatemala_codigo_unico_de_identificacion.h"

void example_describe(void) {
    guatemala_codigo_unico_de_identificacion_result result = guatemala_codigo_unico_de_identificacion_validate("§643 13860 0101");
    assert(result == GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(guatemala_codigo_unico_de_identificacion_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2643 13860 0101` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` |
| `2643138602301` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE` |
| `2643138600118` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE` |
| `2643138600117` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` |
| `264313860010` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH` |
| `§643 13860 0101` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS` |

## Format

Thirteen digits, written 4-5-4 on the DPI card: eight assigned in sequence, one check digit, then two for the department and two for the municipality of birth (RENAP). RENAP does not publish the check-digit formula; open-source validators use weights 2 to 9 over the first eight digits, modulo 11, but that is not confirmed by the registry.

## Validation rules

Thirteen digits: eight assigned in sequence, a check digit, a two-digit department (01 to 22) and a two-digit municipality within it. RENAP does not publish the check-digit formula, so the department and the municipality are checked, not the check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§643 13860 0101` |
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH` | too few or too many characters once separators are removed | `264313860010` |
| `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `2643138602301` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_validate(const char *value)` | Check a value: `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK`, or the kind of the first rule it broke. |
| `bool guatemala_codigo_unico_de_identificacion_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t guatemala_codigo_unico_de_identificacion_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `guatemala_codigo_unico_de_identificacion_validate_n`, `guatemala_codigo_unico_de_identificacion_is_valid_n`, `guatemala_codigo_unico_de_identificacion_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `guatemala_codigo_unico_de_identificacion_result guatemala_codigo_unico_de_identificacion_parse(const char *value, guatemala_codigo_unico_de_identificacion_value *out)` | Validate and keep the compact form in a `guatemala_codigo_unico_de_identificacion_value`. |
| `const char *guatemala_codigo_unico_de_identificacion_describe(guatemala_codigo_unico_de_identificacion_result result)` | A short description of the rule, which never contains any part of the input. |
| `guatemala_codigo_unico_de_identificacion_result` | `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_OK` (0), `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS`, `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_LENGTH`, `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHECKSUM`, `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_DATE`, `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `guatemala_codigo_unico_de_identificacion_` or `GUATEMALA_CODIGO_UNICO_DE_IDENTIFICACION_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/guatemala_codigo_unico_de_identificacion.h`.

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
- **Same as Rust.** Results match the Rust crate `guatemala-codigo-unico-de-identificacion` for every input.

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

- [RENAP: ¿Qué es el CUI?](https://www.renap.gob.gt/sites/default/files/boletines-publicaciones/inforenap_163_-_08042021_-_que_es_el_cui.pdf)
- [Specification](spec/index.md)
- Lily Design System `guatemala-codigo-unico-de-identificacion-input` and `guatemala-codigo-unico-de-identificacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
