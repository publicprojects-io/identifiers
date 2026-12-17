# luxembourg-matricule-with-c

Validate the **National Identification Number (Matricule)** of **Luxembourg** — Numéro d'Identification Nationale (Matricule) (Luxembourg) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`luxembourg-matricule`](https://github.com/publicprojects-io/luxembourg-matricule/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

**Where to find it:** Printed on the Luxembourg eID card and required for CCSS (Centre commun de la sécurité sociale) health-insurance registration, tax, and social-security records.

| | |
|---|---|
| Country | Luxembourg, ISO 3166 code `LU` |
| Identifier | National Identification Number (Matricule) |
| Native name | Numéro d'Identification Nationale (Matricule) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/luxembourg_matricule.h` and `src/luxembourg_matricule.c` into your project, or build the static library:

```sh
make            # build/libluxembourg_matricule.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "luxembourg_matricule.h"`.

## Quick start

```c
#include "luxembourg_matricule.h"

/* A well-formed value passes. */
luxembourg_matricule_validate("1893 1201 05732"); /* LUXEMBOURG_MATRICULE_OK */
luxembourg_matricule_is_valid("1893 1201 05732"); /* true */

/* A malformed value fails with the rule it broke. */
luxembourg_matricule_validate("§893 1201 05732"); /* LUXEMBOURG_MATRICULE_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "luxembourg_matricule.h"

void example_validate(void) {
    const char *typed = "1893 1201 05732";
    if (luxembourg_matricule_validate(typed) == LUXEMBOURG_MATRICULE_OK) {
        /* Accept the value. */
    }
    assert(luxembourg_matricule_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "luxembourg_matricule.h"

static const char *message(luxembourg_matricule_result result) {
    switch (result) {
    case LUXEMBOURG_MATRICULE_OK:
        return "";
    case LUXEMBOURG_MATRICULE_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case LUXEMBOURG_MATRICULE_LENGTH:
        return "This number has the wrong number of characters.";
    case LUXEMBOURG_MATRICULE_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case LUXEMBOURG_MATRICULE_DATE:
        return "The date of birth in this number is not a real date.";
    case LUXEMBOURG_MATRICULE_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(luxembourg_matricule_validate("§893 1201 05732")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "luxembourg_matricule.h"

void example_parse(void) {
    luxembourg_matricule_value id;
    if (luxembourg_matricule_parse("1893 1201 05732", &id) == LUXEMBOURG_MATRICULE_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1893120105732") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "luxembourg_matricule.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = luxembourg_matricule_compact("1893 1201 05732", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1893120105732") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "luxembourg_matricule.h"

void example_many(void) {
    const char *inputs[] = {"1893 1201 05732", "§893 1201 05732", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (luxembourg_matricule_is_valid(inputs[i])) {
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
#include "luxembourg_matricule.h"

void example_describe(void) {
    luxembourg_matricule_result result = luxembourg_matricule_validate("§893 1201 05732");
    assert(result == LUXEMBOURG_MATRICULE_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(luxembourg_matricule_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1893 1201 05732` | `LUXEMBOURG_MATRICULE_OK` |
| `1893120105742` | `LUXEMBOURG_MATRICULE_CHECKSUM` |
| `1893120105733` | `LUXEMBOURG_MATRICULE_CHECKSUM` |
| `1893130105732` | `LUXEMBOURG_MATRICULE_DATE` |
| `189312010573` | `LUXEMBOURG_MATRICULE_LENGTH` |
| `§893 1201 05732` | `LUXEMBOURG_MATRICULE_CHARACTERS` |

## Format

Thirteen digits in the form YYYYMMDDNNNCC: the first eight digits encode date of birth (YYYYMMDD); the next three are a sequence number; the twelfth digit is a Luhn (Modulus-10) check digit computed over the first eleven digits; the thirteenth digit is a second, independent check digit computed with the Verhoeff algorithm over the first eleven digits.

## Validation rules

Thirteen digits: the date of birth YYYYMMDD, a three-digit serial, a Luhn check digit over the first eleven digits, and a Verhoeff check digit over the same eleven digits.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LUXEMBOURG_MATRICULE_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§893 1201 05732` |
| `LUXEMBOURG_MATRICULE_LENGTH` | too few or too many characters once separators are removed | `189312010573` |
| `LUXEMBOURG_MATRICULE_DATE` | the embedded date of birth is not a real calendar date | `1893130105732` |
| `LUXEMBOURG_MATRICULE_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1893120105742` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `luxembourg_matricule_result luxembourg_matricule_validate(const char *value)` | Check a value: `LUXEMBOURG_MATRICULE_OK`, or the kind of the first rule it broke. |
| `bool luxembourg_matricule_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t luxembourg_matricule_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `luxembourg_matricule_validate_n`, `luxembourg_matricule_is_valid_n`, `luxembourg_matricule_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `luxembourg_matricule_result luxembourg_matricule_parse(const char *value, luxembourg_matricule_value *out)` | Validate and keep the compact form in a `luxembourg_matricule_value`. |
| `const char *luxembourg_matricule_describe(luxembourg_matricule_result result)` | A short description of the rule, which never contains any part of the input. |
| `luxembourg_matricule_result` | `LUXEMBOURG_MATRICULE_OK` (0), `LUXEMBOURG_MATRICULE_CHARACTERS`, `LUXEMBOURG_MATRICULE_LENGTH`, `LUXEMBOURG_MATRICULE_CHECKSUM`, `LUXEMBOURG_MATRICULE_DATE`, `LUXEMBOURG_MATRICULE_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `LUXEMBOURG_MATRICULE_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `luxembourg_matricule_` or `LUXEMBOURG_MATRICULE_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/luxembourg_matricule.h`.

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
- **Same as Rust.** Results match the Rust crate `luxembourg-matricule` for every input.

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

- [Numéro d'identification national](https://ccss.public.lu/fr/glossaire/numero-identification-national/matricule-national.html)
- [Specification](spec/index.md)
- Lily Design System `luxembourg-matricule-input` and `luxembourg-matricule-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
