# mexico-clave-unica-de-registro-de-poblacion-with-c

Validate the **Unique Population Registry Code (CURP)** of **Mexico** — Clave Única de Registro de Población (CURP) (México) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`mexico-clave-unica-de-registro-de-poblacion`](https://github.com/publicprojects-io/mexico-clave-unica-de-registro-de-poblacion/tree/main/implementations/rust): same rules, same results.

## Introduction

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each of the first surname, second surname, and given name; then a disambiguating character and a trailing check digit. Required to register with IMSS, ISSSTE, and other public health institutions.

**Where to find it:** Printed on the CURP certificate issued by RENAPO, and on Mexican identity documents including the INE voter card and (for minors) birth certificates.

| | |
|---|---|
| Country | Mexico (México), ISO 3166 code `MX` |
| Identifier | Unique Population Registry Code (CURP) |
| Native name | Clave Única de Registro de Población (CURP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/mexico_clave_unica_de_registro_de_poblacion.h` and `src/mexico_clave_unica_de_registro_de_poblacion.c` into your project, or build the static library:

```sh
make            # build/libmexico_clave_unica_de_registro_de_poblacion.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "mexico_clave_unica_de_registro_de_poblacion.h"`.

## Quick start

```c
#include "mexico_clave_unica_de_registro_de_poblacion.h"

/* A well-formed value passes. */
mexico_clave_unica_de_registro_de_poblacion_validate("GODE561231HDFRRN00"); /* MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK */
mexico_clave_unica_de_registro_de_poblacion_is_valid("GODE561231HDFRRN00"); /* true */

/* A malformed value fails with the rule it broke. */
mexico_clave_unica_de_registro_de_poblacion_validate("§ODE561231HDFRRN00"); /* MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "mexico_clave_unica_de_registro_de_poblacion.h"

void example_validate(void) {
    const char *typed = "GODE561231HDFRRN00";
    if (mexico_clave_unica_de_registro_de_poblacion_validate(typed) == MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK) {
        /* Accept the value. */
    }
    assert(mexico_clave_unica_de_registro_de_poblacion_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "mexico_clave_unica_de_registro_de_poblacion.h"

static const char *message(mexico_clave_unica_de_registro_de_poblacion_result result) {
    switch (result) {
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK:
        return "";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH:
        return "This number has the wrong number of characters.";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE:
        return "The date of birth in this number is not a real date.";
    case MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(mexico_clave_unica_de_registro_de_poblacion_validate("§ODE561231HDFRRN00")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "mexico_clave_unica_de_registro_de_poblacion.h"

void example_parse(void) {
    mexico_clave_unica_de_registro_de_poblacion_value id;
    if (mexico_clave_unica_de_registro_de_poblacion_parse("GODE561231HDFRRN00", &id) == MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "GODE561231HDFRRN00") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "mexico_clave_unica_de_registro_de_poblacion.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = mexico_clave_unica_de_registro_de_poblacion_compact("GODE561231HDFRRN00", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "GODE561231HDFRRN00") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "mexico_clave_unica_de_registro_de_poblacion.h"

void example_many(void) {
    const char *inputs[] = {"GODE561231HDFRRN00", "§ODE561231HDFRRN00", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (mexico_clave_unica_de_registro_de_poblacion_is_valid(inputs[i])) {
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
#include "mexico_clave_unica_de_registro_de_poblacion.h"

void example_describe(void) {
    mexico_clave_unica_de_registro_de_poblacion_result result = mexico_clave_unica_de_registro_de_poblacion_validate("§ODE561231HDFRRN00");
    assert(result == MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(mexico_clave_unica_de_registro_de_poblacion_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `GODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` |
| `HEGG560427MVZRRL04` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` |
| `GODE561231HDFRRN0` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH` |
| `0ODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` |
| `GODE560231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE` |
| `AODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM` |
| `GODE560229XDFRRN04` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` |
| `GODE561231ÑDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` |
| `GODE561231ZDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` |
| `§ODE561231HDFRRN00` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS` |

## Format

Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth: first letter of the first surname plus its first internal vowel; first letter of the second surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from each surname and the given name; then a disambiguating character and a trailing check digit.

## Validation rules

Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and consonant block, a disambiguating character, and a check digit from the position-weighted (18 down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ODE561231HDFRRN00` |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH` | too few or too many characters once separators are removed | `GODE561231HDFRRN0` |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0ODE561231HDFRRN00` |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE` | the embedded date of birth is not a real calendar date | `GODE560231HDFRRN00` |
| `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `AODE561231HDFRRN00` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `mexico_clave_unica_de_registro_de_poblacion_result mexico_clave_unica_de_registro_de_poblacion_validate(const char *value)` | Check a value: `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK`, or the kind of the first rule it broke. |
| `bool mexico_clave_unica_de_registro_de_poblacion_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t mexico_clave_unica_de_registro_de_poblacion_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `mexico_clave_unica_de_registro_de_poblacion_validate_n`, `mexico_clave_unica_de_registro_de_poblacion_is_valid_n`, `mexico_clave_unica_de_registro_de_poblacion_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `mexico_clave_unica_de_registro_de_poblacion_result mexico_clave_unica_de_registro_de_poblacion_parse(const char *value, mexico_clave_unica_de_registro_de_poblacion_value *out)` | Validate and keep the compact form in a `mexico_clave_unica_de_registro_de_poblacion_value`. |
| `const char *mexico_clave_unica_de_registro_de_poblacion_describe(mexico_clave_unica_de_registro_de_poblacion_result result)` | A short description of the rule, which never contains any part of the input. |
| `mexico_clave_unica_de_registro_de_poblacion_result` | `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_OK` (0), `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS`, `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_LENGTH`, `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHECKSUM`, `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_DATE`, `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `mexico_clave_unica_de_registro_de_poblacion_` or `MEXICO_CLAVE_UNICA_DE_REGISTRO_DE_POBLACION_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/mexico_clave_unica_de_registro_de_poblacion.h`.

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
- **Same as Rust.** Results match the Rust crate `mexico-clave-unica-de-registro-de-poblacion` for every input.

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

- [Unique Population Registry Code](https://en.wikipedia.org/wiki/Unique_Population_Registry_Code)
- [Specification](spec/index.md)
- Lily Design System `mexico-clave-unica-de-registro-de-poblacion-input` and `mexico-clave-unica-de-registro-de-poblacion-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
