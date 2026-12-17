# romania-cod-numeric-personal-with-c

Validate the **Personal Numerical Code (CNP)** of **Romania** — Cod Numeric Personal (CNP) (România) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`romania-cod-numeric-personal`](https://github.com/publicprojects-io/romania-cod-numeric-personal/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident, 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a check digit computed by weighted multiplication with the constant 279146358279 modulo 11 (remainder 10 maps to 1).

**Where to find it:** Romanian Birth Certificate, Identity Card (Carte de Identitate), and Driving Licence.

| | |
|---|---|
| Country | Romania (România), ISO 3166 code `RO` |
| Identifier | Personal Numerical Code (CNP) |
| Native name | Cod Numeric Personal (CNP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/romania_cod_numeric_personal.h` and `src/romania_cod_numeric_personal.c` into your project, or build the static library:

```sh
make            # build/libromania_cod_numeric_personal.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "romania_cod_numeric_personal.h"`.

## Quick start

```c
#include "romania_cod_numeric_personal.h"

/* A well-formed value passes. */
romania_cod_numeric_personal_validate("1800101221144"); /* ROMANIA_COD_NUMERIC_PERSONAL_OK */
romania_cod_numeric_personal_is_valid("1800101221144"); /* true */

/* A malformed value fails with the rule it broke. */
romania_cod_numeric_personal_validate("§800101221144"); /* ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "romania_cod_numeric_personal.h"

void example_validate(void) {
    const char *typed = "1800101221144";
    if (romania_cod_numeric_personal_validate(typed) == ROMANIA_COD_NUMERIC_PERSONAL_OK) {
        /* Accept the value. */
    }
    assert(romania_cod_numeric_personal_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "romania_cod_numeric_personal.h"

static const char *message(romania_cod_numeric_personal_result result) {
    switch (result) {
    case ROMANIA_COD_NUMERIC_PERSONAL_OK:
        return "";
    case ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ROMANIA_COD_NUMERIC_PERSONAL_LENGTH:
        return "This number has the wrong number of characters.";
    case ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ROMANIA_COD_NUMERIC_PERSONAL_DATE:
        return "The date of birth in this number is not a real date.";
    case ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(romania_cod_numeric_personal_validate("§800101221144")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "romania_cod_numeric_personal.h"

void example_parse(void) {
    romania_cod_numeric_personal_value id;
    if (romania_cod_numeric_personal_parse("1800101221144", &id) == ROMANIA_COD_NUMERIC_PERSONAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1800101221144") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "romania_cod_numeric_personal.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = romania_cod_numeric_personal_compact("1800101221144", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1800101221144") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "romania_cod_numeric_personal.h"

void example_many(void) {
    const char *inputs[] = {"1800101221144", "§800101221144", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (romania_cod_numeric_personal_is_valid(inputs[i])) {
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
#include "romania_cod_numeric_personal.h"

void example_describe(void) {
    romania_cod_numeric_personal_result result = romania_cod_numeric_personal_validate("§800101221144");
    assert(result == ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(romania_cod_numeric_personal_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1800101221144` | `ROMANIA_COD_NUMERIC_PERSONAL_OK` |
| `1800101221145` | `ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM` |
| `1800101991144` | `ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE` |
| `1800231221144` | `ROMANIA_COD_NUMERIC_PERSONAL_DATE` |
| `180010122114` | `ROMANIA_COD_NUMERIC_PERSONAL_LENGTH` |
| `180010122114x` | `ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS` |
| `5000229510010` | `ROMANIA_COD_NUMERIC_PERSONAL_OK` |
| `7990229010012` | `ROMANIA_COD_NUMERIC_PERSONAL_OK` |
| `1800101010041` | `ROMANIA_COD_NUMERIC_PERSONAL_OK` |
| `0800101221144` | `ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE` |
| `1800101471144` | `ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE` |
| `3000229010010` | `ROMANIA_COD_NUMERIC_PERSONAL_DATE` |
| `§800101221144` | `ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS` |

## Format

13 digits: gender and century (1/3/5/7 male; 2/4/6/8 female; 9 foreigner), date of birth (YYMMDD), country zone (01-52, or 99 for Bucharest sectors), serial (3 digits), and a Modulus-11 checksum digit.

## Validation rules

Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52) and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the 2000s); a foreign resident's (7, 8, 9) is not encoded.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `180010122114x` |
| `ROMANIA_COD_NUMERIC_PERSONAL_LENGTH` | too few or too many characters once separators are removed | `180010122114` |
| `ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1800101991144` |
| `ROMANIA_COD_NUMERIC_PERSONAL_DATE` | the embedded date of birth is not a real calendar date | `1800231221144` |
| `ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `1800101221145` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `romania_cod_numeric_personal_result romania_cod_numeric_personal_validate(const char *value)` | Check a value: `ROMANIA_COD_NUMERIC_PERSONAL_OK`, or the kind of the first rule it broke. |
| `bool romania_cod_numeric_personal_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t romania_cod_numeric_personal_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `romania_cod_numeric_personal_validate_n`, `romania_cod_numeric_personal_is_valid_n`, `romania_cod_numeric_personal_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `romania_cod_numeric_personal_result romania_cod_numeric_personal_parse(const char *value, romania_cod_numeric_personal_value *out)` | Validate and keep the compact form in a `romania_cod_numeric_personal_value`. |
| `const char *romania_cod_numeric_personal_describe(romania_cod_numeric_personal_result result)` | A short description of the rule, which never contains any part of the input. |
| `romania_cod_numeric_personal_result` | `ROMANIA_COD_NUMERIC_PERSONAL_OK` (0), `ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS`, `ROMANIA_COD_NUMERIC_PERSONAL_LENGTH`, `ROMANIA_COD_NUMERIC_PERSONAL_CHECKSUM`, `ROMANIA_COD_NUMERIC_PERSONAL_DATE`, `ROMANIA_COD_NUMERIC_PERSONAL_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ROMANIA_COD_NUMERIC_PERSONAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `romania_cod_numeric_personal_` or `ROMANIA_COD_NUMERIC_PERSONAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/romania_cod_numeric_personal.h`.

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
- **Same as Rust.** Results match the Rust crate `romania-cod-numeric-personal` for every input.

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

- [National identification number — Romania](https://en.wikipedia.org/wiki/National_identification_number#Romania)
- [Specification](spec/index.md)
- Lily Design System `romania-cod-numeric-personal-input` and `romania-cod-numeric-personal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
