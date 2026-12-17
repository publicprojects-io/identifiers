# iran-kod-e-melli-with-c

Validate the **National Code** of **Iran** — کد ملی (Kod-e Melli) (ایران (Īrān)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`iran-kod-e-melli`](https://github.com/publicprojects-io/iran-kod-e-melli/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

**Where to find it:** Printed on the National Card (کارت ملی) and on the birth certificate, and asked for by banks, insurers, hospitals and government services.

| | |
|---|---|
| Country | Iran (ایران (Īrān)), ISO 3166 code `IR` |
| Identifier | National Code |
| Native name | کد ملی (Kod-e Melli) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/iran_kod_e_melli.h` and `src/iran_kod_e_melli.c` into your project, or build the static library:

```sh
make            # build/libiran_kod_e_melli.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "iran_kod_e_melli.h"`.

## Quick start

```c
#include "iran_kod_e_melli.h"

/* A well-formed value passes. */
iran_kod_e_melli_validate("0499370899"); /* IRAN_KOD_E_MELLI_OK */
iran_kod_e_melli_is_valid("0499370899"); /* true */

/* A malformed value fails with the rule it broke. */
iran_kod_e_melli_validate("§499370899"); /* IRAN_KOD_E_MELLI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "iran_kod_e_melli.h"

void example_validate(void) {
    const char *typed = "0499370899";
    if (iran_kod_e_melli_validate(typed) == IRAN_KOD_E_MELLI_OK) {
        /* Accept the value. */
    }
    assert(iran_kod_e_melli_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "iran_kod_e_melli.h"

static const char *message(iran_kod_e_melli_result result) {
    switch (result) {
    case IRAN_KOD_E_MELLI_OK:
        return "";
    case IRAN_KOD_E_MELLI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case IRAN_KOD_E_MELLI_LENGTH:
        return "This number has the wrong number of characters.";
    case IRAN_KOD_E_MELLI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case IRAN_KOD_E_MELLI_DATE:
        return "The date of birth in this number is not a real date.";
    case IRAN_KOD_E_MELLI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(iran_kod_e_melli_validate("§499370899")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "iran_kod_e_melli.h"

void example_parse(void) {
    iran_kod_e_melli_value id;
    if (iran_kod_e_melli_parse("0499370899", &id) == IRAN_KOD_E_MELLI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "0499370899") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "iran_kod_e_melli.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = iran_kod_e_melli_compact("0499370899", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "0499370899") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "iran_kod_e_melli.h"

void example_many(void) {
    const char *inputs[] = {"0499370899", "§499370899", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (iran_kod_e_melli_is_valid(inputs[i])) {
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
#include "iran_kod_e_melli.h"

void example_describe(void) {
    iran_kod_e_melli_result result = iran_kod_e_melli_validate("§499370899");
    assert(result == IRAN_KOD_E_MELLI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(iran_kod_e_melli_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0499370899` | `IRAN_KOD_E_MELLI_OK` |
| `0499370898` | `IRAN_KOD_E_MELLI_CHECKSUM` |
| `1111111111` | `IRAN_KOD_E_MELLI_STRUCTURE` |
| `049937089` | `IRAN_KOD_E_MELLI_LENGTH` |
| `049937089x` | `IRAN_KOD_E_MELLI_CHARACTERS` |
| `0499370090` | `IRAN_KOD_E_MELLI_OK` |
| `0499370041` | `IRAN_KOD_E_MELLI_OK` |
| `0499370890` | `IRAN_KOD_E_MELLI_CHECKSUM` |
| `§499370899` | `IRAN_KOD_E_MELLI_CHARACTERS` |

## Format

Ten digits whose last digit is a check digit. The first nine digits are multiplied by 10,9,8,7,6,5,4,3,2 and summed; with r the sum's Modulus-11 remainder, the check digit is r when r is less than 2, otherwise 11 minus r. A number whose ten digits are all the same is never valid.

## Validation rules

Ten digits, not one digit repeated ten times, and a check from the first nine times 10 down to 2 modulo 11 (a remainder under 2 is the check itself, else 11 minus it).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `IRAN_KOD_E_MELLI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `049937089x` |
| `IRAN_KOD_E_MELLI_LENGTH` | too few or too many characters once separators are removed | `049937089` |
| `IRAN_KOD_E_MELLI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1111111111` |
| `IRAN_KOD_E_MELLI_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0499370898` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `iran_kod_e_melli_result iran_kod_e_melli_validate(const char *value)` | Check a value: `IRAN_KOD_E_MELLI_OK`, or the kind of the first rule it broke. |
| `bool iran_kod_e_melli_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t iran_kod_e_melli_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `iran_kod_e_melli_validate_n`, `iran_kod_e_melli_is_valid_n`, `iran_kod_e_melli_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `iran_kod_e_melli_result iran_kod_e_melli_parse(const char *value, iran_kod_e_melli_value *out)` | Validate and keep the compact form in a `iran_kod_e_melli_value`. |
| `const char *iran_kod_e_melli_describe(iran_kod_e_melli_result result)` | A short description of the rule, which never contains any part of the input. |
| `iran_kod_e_melli_result` | `IRAN_KOD_E_MELLI_OK` (0), `IRAN_KOD_E_MELLI_CHARACTERS`, `IRAN_KOD_E_MELLI_LENGTH`, `IRAN_KOD_E_MELLI_CHECKSUM`, `IRAN_KOD_E_MELLI_DATE`, `IRAN_KOD_E_MELLI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `IRAN_KOD_E_MELLI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `iran_kod_e_melli_` or `IRAN_KOD_E_MELLI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/iran_kod_e_melli.h`.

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
- **Same as Rust.** Results match the Rust crate `iran-kod-e-melli` for every input.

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

- [Iranian identity card](https://en.wikipedia.org/wiki/Iranian_identity_card)
- [Specification](spec/index.md)
- Lily Design System `iran-kod-e-melli-input` and `iran-kod-e-melli-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
