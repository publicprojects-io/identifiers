# qazaqstan-zheke-saikestendiru-nomiri-with-c

Validate the **Individual Identification Number (IIN)** of **Kazakhstan** — Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) (Қазақстан (Qazaqstan)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`qazaqstan-zheke-saikestendiru-nomiri`](https://github.com/publicprojects-io/qazaqstan-zheke-saikestendiru-nomiri/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

**Where to find it:** Printed on the identity card and passport, and used as the personal tax number and in every eGov service.

| | |
|---|---|
| Country | Kazakhstan (Қазақстан (Qazaqstan)), ISO 3166 code `KZ` |
| Identifier | Individual Identification Number (IIN) |
| Native name | Жеке сәйкестендіру нөмірі, ЖСН (Jeke säikestendıru nömırı) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/qazaqstan_zheke_saikestendiru_nomiri.h` and `src/qazaqstan_zheke_saikestendiru_nomiri.c` into your project, or build the static library:

```sh
make            # build/libqazaqstan_zheke_saikestendiru_nomiri.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "qazaqstan_zheke_saikestendiru_nomiri.h"`.

## Quick start

```c
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

/* A well-formed value passes. */
qazaqstan_zheke_saikestendiru_nomiri_validate("950101300016"); /* QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK */
qazaqstan_zheke_saikestendiru_nomiri_is_valid("950101300016"); /* true */

/* A malformed value fails with the rule it broke. */
qazaqstan_zheke_saikestendiru_nomiri_validate("§50101300016"); /* QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

void example_validate(void) {
    const char *typed = "950101300016";
    if (qazaqstan_zheke_saikestendiru_nomiri_validate(typed) == QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK) {
        /* Accept the value. */
    }
    assert(qazaqstan_zheke_saikestendiru_nomiri_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

static const char *message(qazaqstan_zheke_saikestendiru_nomiri_result result) {
    switch (result) {
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK:
        return "";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH:
        return "This number has the wrong number of characters.";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE:
        return "The date of birth in this number is not a real date.";
    case QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(qazaqstan_zheke_saikestendiru_nomiri_validate("§50101300016")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

void example_parse(void) {
    qazaqstan_zheke_saikestendiru_nomiri_value id;
    if (qazaqstan_zheke_saikestendiru_nomiri_parse("950101300016", &id) == QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "950101300016") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = qazaqstan_zheke_saikestendiru_nomiri_compact("950101300016", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "950101300016") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

void example_many(void) {
    const char *inputs[] = {"950101300016", "§50101300016", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (qazaqstan_zheke_saikestendiru_nomiri_is_valid(inputs[i])) {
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
#include "qazaqstan_zheke_saikestendiru_nomiri.h"

void example_describe(void) {
    qazaqstan_zheke_saikestendiru_nomiri_result result = qazaqstan_zheke_saikestendiru_nomiri_validate("§50101300016");
    assert(result == QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(qazaqstan_zheke_saikestendiru_nomiri_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `950101300016` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK` |
| `850101701234` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE` |
| `851301501234` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE` |
| `8501015012` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH` |
| `050101300016` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM` |
| `§50101300016` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS` |

## Format

Twelve digits: the date of birth as YYMMDD, a digit for century and sex, a four-digit serial and a check digit. The check digit is the sum of the first eleven digits times the weights 1 to 11, modulo 11; if that is 10, repeat with the weights 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, and if it is 10 again the number is not issued.

## Validation rules

Twelve digits: YYMMDD, a century-and-sex digit 1 to 6 (1 and 2 the 1800s, 3 and 4 the 1900s, 5 and 6 the 2000s), four more digits, and a check: the first eleven digits times 1 to 11 modulo 11, or when that is 10 times 3 to 11, 1, 2 modulo 11; a check of 10 again is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§50101300016` |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH` | too few or too many characters once separators are removed | `8501015012` |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `850101701234` |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE` | the embedded date of birth is not a real calendar date | `851301501234` |
| `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `050101300016` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `qazaqstan_zheke_saikestendiru_nomiri_result qazaqstan_zheke_saikestendiru_nomiri_validate(const char *value)` | Check a value: `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK`, or the kind of the first rule it broke. |
| `bool qazaqstan_zheke_saikestendiru_nomiri_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t qazaqstan_zheke_saikestendiru_nomiri_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `qazaqstan_zheke_saikestendiru_nomiri_validate_n`, `qazaqstan_zheke_saikestendiru_nomiri_is_valid_n`, `qazaqstan_zheke_saikestendiru_nomiri_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `qazaqstan_zheke_saikestendiru_nomiri_result qazaqstan_zheke_saikestendiru_nomiri_parse(const char *value, qazaqstan_zheke_saikestendiru_nomiri_value *out)` | Validate and keep the compact form in a `qazaqstan_zheke_saikestendiru_nomiri_value`. |
| `const char *qazaqstan_zheke_saikestendiru_nomiri_describe(qazaqstan_zheke_saikestendiru_nomiri_result result)` | A short description of the rule, which never contains any part of the input. |
| `qazaqstan_zheke_saikestendiru_nomiri_result` | `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_OK` (0), `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS`, `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_LENGTH`, `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHECKSUM`, `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_DATE`, `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `qazaqstan_zheke_saikestendiru_nomiri_` or `QAZAQSTAN_ZHEKE_SAIKESTENDIRU_NOMIRI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/qazaqstan_zheke_saikestendiru_nomiri.h`.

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
- **Same as Rust.** Results match the Rust crate `qazaqstan-zheke-saikestendiru-nomiri` for every input.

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

- [OECD: Kazakhstan TIN](https://www.oecd.org/tax/automatic-exchange/crs-implementation-and-assistance/tax-identification-numbers/Kazakhstan-TIN.pdf)
- [Specification](spec/index.md)
- Lily Design System `qazaqstan-zheke-saikestendiru-nomiri-input` and `qazaqstan-zheke-saikestendiru-nomiri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
