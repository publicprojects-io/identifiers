# espana-codigo-de-identificacion-fiscal-with-c

Validate the **Tax Identification Number** of **Spain** — Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) (España) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`espana-codigo-de-identificacion-fiscal`](https://github.com/publicprojects-io/espana-codigo-de-identificacion-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: eight digits plus a control letter (the letters I, Ñ, O, and U are not used). Example: 99111222J. For Spanish citizens the NIF equals the DNI; foreign residents use the NIE (leading letter X, Y, or Z). Since 2008 the CIF form is reserved for legal entities, while NIF designates natural persons.

**Where to find it:** Spanish national identity card (DNI), the residence card (NIE) for foreign residents, the driving licence, and the social security card.

| | |
|---|---|
| Country | Spain (España), ISO 3166 code `ES` |
| Identifier | Tax Identification Number |
| Native name | Código de Identificación Fiscal (CIF) / Número de Identificación Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/espana_codigo_de_identificacion_fiscal.h` and `src/espana_codigo_de_identificacion_fiscal.c` into your project, or build the static library:

```sh
make            # build/libespana_codigo_de_identificacion_fiscal.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "espana_codigo_de_identificacion_fiscal.h"`.

## Quick start

```c
#include "espana_codigo_de_identificacion_fiscal.h"

/* A well-formed value passes. */
espana_codigo_de_identificacion_fiscal_validate("12345678Z"); /* ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK */
espana_codigo_de_identificacion_fiscal_is_valid("12345678Z"); /* true */

/* A malformed value fails with the rule it broke. */
espana_codigo_de_identificacion_fiscal_validate("§2345678Z"); /* ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "espana_codigo_de_identificacion_fiscal.h"

void example_validate(void) {
    const char *typed = "12345678Z";
    if (espana_codigo_de_identificacion_fiscal_validate(typed) == ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK) {
        /* Accept the value. */
    }
    assert(espana_codigo_de_identificacion_fiscal_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "espana_codigo_de_identificacion_fiscal.h"

static const char *message(espana_codigo_de_identificacion_fiscal_result result) {
    switch (result) {
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK:
        return "";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH:
        return "This number has the wrong number of characters.";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_DATE:
        return "The date of birth in this number is not a real date.";
    case ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(espana_codigo_de_identificacion_fiscal_validate("§2345678Z")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "espana_codigo_de_identificacion_fiscal.h"

void example_parse(void) {
    espana_codigo_de_identificacion_fiscal_value id;
    if (espana_codigo_de_identificacion_fiscal_parse("12345678Z", &id) == ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "12345678Z") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "espana_codigo_de_identificacion_fiscal.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = espana_codigo_de_identificacion_fiscal_compact("12345678Z", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "12345678Z") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "espana_codigo_de_identificacion_fiscal.h"

void example_many(void) {
    const char *inputs[] = {"12345678Z", "§2345678Z", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (espana_codigo_de_identificacion_fiscal_is_valid(inputs[i])) {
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
#include "espana_codigo_de_identificacion_fiscal.h"

void example_describe(void) {
    espana_codigo_de_identificacion_fiscal_result result = espana_codigo_de_identificacion_fiscal_validate("§2345678Z");
    assert(result == ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(espana_codigo_de_identificacion_fiscal_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `12345678Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `00000000T` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `00000022E` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `12345678A` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` |
| `12345678U` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` |
| `1234567Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH` |
| `12345678z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` |
| `X2345678Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE` |
| `99111222J` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` |
| `99111222M` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` |
| `§2345678Z` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` |

## Format

9 characters: 8 numbers and a control letter (the letters I, Ñ, O, and U are not used).

## Validation rules

Eight digits and a control letter: the number modulo 23 looked up in TRWAGMYFPDXBNJZSQVHLCKE (so the letters I, Ñ, O and U are never used). Upper case; a foreigner's NIE and a company's CIF have other shapes and are not covered.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678z` |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH` | too few or too many characters once separators are removed | `1234567Z` |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `X2345678Z` |
| `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `12345678A` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_validate(const char *value)` | Check a value: `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK`, or the kind of the first rule it broke. |
| `bool espana_codigo_de_identificacion_fiscal_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t espana_codigo_de_identificacion_fiscal_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `espana_codigo_de_identificacion_fiscal_validate_n`, `espana_codigo_de_identificacion_fiscal_is_valid_n`, `espana_codigo_de_identificacion_fiscal_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `espana_codigo_de_identificacion_fiscal_result espana_codigo_de_identificacion_fiscal_parse(const char *value, espana_codigo_de_identificacion_fiscal_value *out)` | Validate and keep the compact form in a `espana_codigo_de_identificacion_fiscal_value`. |
| `const char *espana_codigo_de_identificacion_fiscal_describe(espana_codigo_de_identificacion_fiscal_result result)` | A short description of the rule, which never contains any part of the input. |
| `espana_codigo_de_identificacion_fiscal_result` | `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_OK` (0), `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS`, `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_LENGTH`, `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHECKSUM`, `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_DATE`, `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `espana_codigo_de_identificacion_fiscal_` or `ESPANA_CODIGO_DE_IDENTIFICACION_FISCAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/espana_codigo_de_identificacion_fiscal.h`.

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
- **Same as Rust.** Results match the Rust crate `espana-codigo-de-identificacion-fiscal` for every input.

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

- [VAT identification number — Spain](https://en.wikipedia.org/wiki/VAT_identification_number#Spain)
- [Specification](spec/index.md)
- Lily Design System `espana-codigo-de-identificacion-fiscal-input` and `espana-codigo-de-identificacion-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
