# al-kuwayt-al-raqm-al-madani-with-c

Validate the **Civil ID Number** of **Kuwait** — الرقم المدني (al-Raqm al-Madanī) (الكويت (al-Kuwayt)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`al-kuwayt-al-raqm-al-madani`](https://github.com/publicprojects-io/al-kuwayt-al-raqm-al-madani/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

**Where to find it:** Printed on the Kuwaiti Civil ID card for citizens and residents, and shown in the Kuwait Mobile ID and Sahel apps.

| | |
|---|---|
| Country | Kuwait (الكويت (al-Kuwayt)), ISO 3166 code `KW` |
| Identifier | Civil ID Number |
| Native name | الرقم المدني (al-Raqm al-Madanī) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/al_kuwayt_al_raqm_al_madani.h` and `src/al_kuwayt_al_raqm_al_madani.c` into your project, or build the static library:

```sh
make            # build/libal_kuwayt_al_raqm_al_madani.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "al_kuwayt_al_raqm_al_madani.h"`.

## Quick start

```c
#include "al_kuwayt_al_raqm_al_madani.h"

/* A well-formed value passes. */
al_kuwayt_al_raqm_al_madani_validate("290011501239"); /* AL_KUWAYT_AL_RAQM_AL_MADANI_OK */
al_kuwayt_al_raqm_al_madani_is_valid("290011501239"); /* true */

/* A malformed value fails with the rule it broke. */
al_kuwayt_al_raqm_al_madani_validate("§90011501239"); /* AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "al_kuwayt_al_raqm_al_madani.h"

void example_validate(void) {
    const char *typed = "290011501239";
    if (al_kuwayt_al_raqm_al_madani_validate(typed) == AL_KUWAYT_AL_RAQM_AL_MADANI_OK) {
        /* Accept the value. */
    }
    assert(al_kuwayt_al_raqm_al_madani_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "al_kuwayt_al_raqm_al_madani.h"

static const char *message(al_kuwayt_al_raqm_al_madani_result result) {
    switch (result) {
    case AL_KUWAYT_AL_RAQM_AL_MADANI_OK:
        return "";
    case AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case AL_KUWAYT_AL_RAQM_AL_MADANI_LENGTH:
        return "This number has the wrong number of characters.";
    case AL_KUWAYT_AL_RAQM_AL_MADANI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case AL_KUWAYT_AL_RAQM_AL_MADANI_DATE:
        return "The date of birth in this number is not a real date.";
    case AL_KUWAYT_AL_RAQM_AL_MADANI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(al_kuwayt_al_raqm_al_madani_validate("§90011501239")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "al_kuwayt_al_raqm_al_madani.h"

void example_parse(void) {
    al_kuwayt_al_raqm_al_madani_value id;
    if (al_kuwayt_al_raqm_al_madani_parse("290011501239", &id) == AL_KUWAYT_AL_RAQM_AL_MADANI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "290011501239") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "al_kuwayt_al_raqm_al_madani.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = al_kuwayt_al_raqm_al_madani_compact("290011501239", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "290011501239") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "al_kuwayt_al_raqm_al_madani.h"

void example_many(void) {
    const char *inputs[] = {"290011501239", "§90011501239", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (al_kuwayt_al_raqm_al_madani_is_valid(inputs[i])) {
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
#include "al_kuwayt_al_raqm_al_madani.h"

void example_describe(void) {
    al_kuwayt_al_raqm_al_madani_result result = al_kuwayt_al_raqm_al_madani_validate("§90011501239");
    assert(result == AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(al_kuwayt_al_raqm_al_madani_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `290011501239` | `AL_KUWAYT_AL_RAQM_AL_MADANI_OK` |
| `29001150123` | `AL_KUWAYT_AL_RAQM_AL_MADANI_LENGTH` |
| `190011501239` | `AL_KUWAYT_AL_RAQM_AL_MADANI_STRUCTURE` |
| `290013501239` | `AL_KUWAYT_AL_RAQM_AL_MADANI_DATE` |
| `290011501238` | `AL_KUWAYT_AL_RAQM_AL_MADANI_CHECKSUM` |
| `290011501247` | `AL_KUWAYT_AL_RAQM_AL_MADANI_OK` |
| `000000000027` | `AL_KUWAYT_AL_RAQM_AL_MADANI_STRUCTURE` |
| `§90011501239` | `AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS` |

## Format

Twelve digits issued by the Public Authority for Civil Information (PACI): a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a Modulus-11 check digit with weights 2 1 6 3 7 9 10 5 8 4 2. PACI does not publish the weights; they are the ones community validators agree on. The same number is the individual tax identification number.

## Validation rules

Twelve digits: a century digit (2 for the 1900s, 3 for the 2000s), the date of birth as YYMMDD, a four-digit serial and a check digit: the first eleven digits times 2 1 6 3 7 9 10 5 8 4 2, summed, modulo 11, subtracted from 11. A result of 10 or 11 is never issued. The Public Authority for Civil Information does not publish the weights; they are the ones community validators agree on, so a checksum failure deserves a second look.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§90011501239` |
| `AL_KUWAYT_AL_RAQM_AL_MADANI_LENGTH` | too few or too many characters once separators are removed | `29001150123` |
| `AL_KUWAYT_AL_RAQM_AL_MADANI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `190011501239` |
| `AL_KUWAYT_AL_RAQM_AL_MADANI_DATE` | the embedded date of birth is not a real calendar date | `290013501239` |
| `AL_KUWAYT_AL_RAQM_AL_MADANI_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `290011501238` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `al_kuwayt_al_raqm_al_madani_result al_kuwayt_al_raqm_al_madani_validate(const char *value)` | Check a value: `AL_KUWAYT_AL_RAQM_AL_MADANI_OK`, or the kind of the first rule it broke. |
| `bool al_kuwayt_al_raqm_al_madani_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t al_kuwayt_al_raqm_al_madani_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `al_kuwayt_al_raqm_al_madani_validate_n`, `al_kuwayt_al_raqm_al_madani_is_valid_n`, `al_kuwayt_al_raqm_al_madani_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `al_kuwayt_al_raqm_al_madani_result al_kuwayt_al_raqm_al_madani_parse(const char *value, al_kuwayt_al_raqm_al_madani_value *out)` | Validate and keep the compact form in a `al_kuwayt_al_raqm_al_madani_value`. |
| `const char *al_kuwayt_al_raqm_al_madani_describe(al_kuwayt_al_raqm_al_madani_result result)` | A short description of the rule, which never contains any part of the input. |
| `al_kuwayt_al_raqm_al_madani_result` | `AL_KUWAYT_AL_RAQM_AL_MADANI_OK` (0), `AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS`, `AL_KUWAYT_AL_RAQM_AL_MADANI_LENGTH`, `AL_KUWAYT_AL_RAQM_AL_MADANI_CHECKSUM`, `AL_KUWAYT_AL_RAQM_AL_MADANI_DATE`, `AL_KUWAYT_AL_RAQM_AL_MADANI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `AL_KUWAYT_AL_RAQM_AL_MADANI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `al_kuwayt_al_raqm_al_madani_` or `AL_KUWAYT_AL_RAQM_AL_MADANI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/al_kuwayt_al_raqm_al_madani.h`.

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
- **Same as Rust.** Results match the Rust crate `al-kuwayt-al-raqm-al-madani` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `al-kuwayt-al-raqm-al-madani-input` and `al-kuwayt-al-raqm-al-madani-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
