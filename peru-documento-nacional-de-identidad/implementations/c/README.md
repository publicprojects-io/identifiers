# peru-documento-nacional-de-identidad-with-c

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/peru_documento_nacional_de_identidad.h` and `src/peru_documento_nacional_de_identidad.c` into your project, or build the static library:

```sh
make            # build/libperu_documento_nacional_de_identidad.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "peru_documento_nacional_de_identidad.h"`.

## Quick start

```c
#include "peru_documento_nacional_de_identidad.h"

/* A well-formed value passes. */
peru_documento_nacional_de_identidad_validate("10117410-2"); /* PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK */
peru_documento_nacional_de_identidad_is_valid("10117410-2"); /* true */

/* A malformed value fails with the rule it broke. */
peru_documento_nacional_de_identidad_validate("§0117410-2"); /* PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "peru_documento_nacional_de_identidad.h"

void example_validate(void) {
    const char *typed = "10117410-2";
    if (peru_documento_nacional_de_identidad_validate(typed) == PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK) {
        /* Accept the value. */
    }
    assert(peru_documento_nacional_de_identidad_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "peru_documento_nacional_de_identidad.h"

static const char *message(peru_documento_nacional_de_identidad_result result) {
    switch (result) {
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK:
        return "";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH:
        return "This number has the wrong number of characters.";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_DATE:
        return "The date of birth in this number is not a real date.";
    case PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(peru_documento_nacional_de_identidad_validate("§0117410-2")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "peru_documento_nacional_de_identidad.h"

void example_parse(void) {
    peru_documento_nacional_de_identidad_value id;
    if (peru_documento_nacional_de_identidad_parse("10117410-2", &id) == PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "101174102") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "peru_documento_nacional_de_identidad.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = peru_documento_nacional_de_identidad_compact("10117410-2", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "101174102") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "peru_documento_nacional_de_identidad.h"

void example_many(void) {
    const char *inputs[] = {"10117410-2", "§0117410-2", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (peru_documento_nacional_de_identidad_is_valid(inputs[i])) {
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
#include "peru_documento_nacional_de_identidad.h"

void example_describe(void) {
    peru_documento_nacional_de_identidad_result result = peru_documento_nacional_de_identidad_validate("§0117410-2");
    assert(result == PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(peru_documento_nacional_de_identidad_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` |
| `10117410` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` |
| `10117410-G` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` |
| `10117410-3` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM` |
| `1011741020` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH` |
| `§0117410-2` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH` | too few or too many characters once separators are removed | `1011741020` |
| `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_validate(const char *value)` | Check a value: `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK`, or the kind of the first rule it broke. |
| `bool peru_documento_nacional_de_identidad_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t peru_documento_nacional_de_identidad_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `peru_documento_nacional_de_identidad_validate_n`, `peru_documento_nacional_de_identidad_is_valid_n`, `peru_documento_nacional_de_identidad_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `peru_documento_nacional_de_identidad_result peru_documento_nacional_de_identidad_parse(const char *value, peru_documento_nacional_de_identidad_value *out)` | Validate and keep the compact form in a `peru_documento_nacional_de_identidad_value`. |
| `const char *peru_documento_nacional_de_identidad_describe(peru_documento_nacional_de_identidad_result result)` | A short description of the rule, which never contains any part of the input. |
| `peru_documento_nacional_de_identidad_result` | `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_OK` (0), `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS`, `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_LENGTH`, `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHECKSUM`, `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_DATE`, `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `peru_documento_nacional_de_identidad_` or `PERU_DOCUMENTO_NACIONAL_DE_IDENTIDAD_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/peru_documento_nacional_de_identidad.h`.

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
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
