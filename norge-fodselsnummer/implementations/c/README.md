# norge-fodselsnummer-with-c

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/norge_fodselsnummer.h` and `src/norge_fodselsnummer.c` into your project, or build the static library:

```sh
make            # build/libnorge_fodselsnummer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "norge_fodselsnummer.h"`.

## Quick start

```c
#include "norge_fodselsnummer.h"

/* A well-formed value passes. */
norge_fodselsnummer_validate("01010750160"); /* NORGE_FODSELSNUMMER_OK */
norge_fodselsnummer_is_valid("01010750160"); /* true */

/* A malformed value fails with the rule it broke. */
norge_fodselsnummer_validate("§1010750160"); /* NORGE_FODSELSNUMMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "norge_fodselsnummer.h"

void example_validate(void) {
    const char *typed = "01010750160";
    if (norge_fodselsnummer_validate(typed) == NORGE_FODSELSNUMMER_OK) {
        /* Accept the value. */
    }
    assert(norge_fodselsnummer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "norge_fodselsnummer.h"

static const char *message(norge_fodselsnummer_result result) {
    switch (result) {
    case NORGE_FODSELSNUMMER_OK:
        return "";
    case NORGE_FODSELSNUMMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case NORGE_FODSELSNUMMER_LENGTH:
        return "This number has the wrong number of characters.";
    case NORGE_FODSELSNUMMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case NORGE_FODSELSNUMMER_DATE:
        return "The date of birth in this number is not a real date.";
    case NORGE_FODSELSNUMMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(norge_fodselsnummer_validate("§1010750160")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "norge_fodselsnummer.h"

void example_parse(void) {
    norge_fodselsnummer_value id;
    if (norge_fodselsnummer_parse("01010750160", &id) == NORGE_FODSELSNUMMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "01010750160") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "norge_fodselsnummer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = norge_fodselsnummer_compact("01010750160", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "01010750160") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "norge_fodselsnummer.h"

void example_many(void) {
    const char *inputs[] = {"01010750160", "§1010750160", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (norge_fodselsnummer_is_valid(inputs[i])) {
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
#include "norge_fodselsnummer.h"

void example_describe(void) {
    norge_fodselsnummer_result result = norge_fodselsnummer_validate("§1010750160");
    assert(result == NORGE_FODSELSNUMMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(norge_fodselsnummer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01010750160` | `NORGE_FODSELSNUMMER_OK` |
| `0101851000` | `NORGE_FODSELSNUMMER_LENGTH` |
| `0101851000x` | `NORGE_FODSELSNUMMER_CHARACTERS` |
| `81010750160` | `NORGE_FODSELSNUMMER_DATE` |
| `11010750160` | `NORGE_FODSELSNUMMER_CHECKSUM` |
| `§1010750160` | `NORGE_FODSELSNUMMER_CHARACTERS` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `NORGE_FODSELSNUMMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `NORGE_FODSELSNUMMER_LENGTH` | too few or too many characters once separators are removed | `0101851000` |
| `NORGE_FODSELSNUMMER_DATE` | the embedded date of birth is not a real calendar date | `81010750160` |
| `NORGE_FODSELSNUMMER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `norge_fodselsnummer_result norge_fodselsnummer_validate(const char *value)` | Check a value: `NORGE_FODSELSNUMMER_OK`, or the kind of the first rule it broke. |
| `bool norge_fodselsnummer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t norge_fodselsnummer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `norge_fodselsnummer_validate_n`, `norge_fodselsnummer_is_valid_n`, `norge_fodselsnummer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `norge_fodselsnummer_result norge_fodselsnummer_parse(const char *value, norge_fodselsnummer_value *out)` | Validate and keep the compact form in a `norge_fodselsnummer_value`. |
| `const char *norge_fodselsnummer_describe(norge_fodselsnummer_result result)` | A short description of the rule, which never contains any part of the input. |
| `norge_fodselsnummer_result` | `NORGE_FODSELSNUMMER_OK` (0), `NORGE_FODSELSNUMMER_CHARACTERS`, `NORGE_FODSELSNUMMER_LENGTH`, `NORGE_FODSELSNUMMER_CHECKSUM`, `NORGE_FODSELSNUMMER_DATE`, `NORGE_FODSELSNUMMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `NORGE_FODSELSNUMMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `norge_fodselsnummer_` or `NORGE_FODSELSNUMMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/norge_fodselsnummer.h`.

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
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
