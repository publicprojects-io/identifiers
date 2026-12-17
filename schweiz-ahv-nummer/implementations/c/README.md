# schweiz-ahv-nummer-with-c

Validate the **Swiss Social Security Number (AHV/AVS Number)** of **Switzerland** — AHV-Nummer / Numéro AVS (Schweiz / Suisse / Svizzera) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`schweiz-ahv-nummer`](https://github.com/publicprojects-io/schweiz-ahv-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008. Used as the key for Switzerland's mandatory universal health-insurance (Krankenversicherung/assurance-maladie) enrolment as well as pensions.

**Where to find it:** Printed on the Swiss health-insurance card (carte d'assuré / Versichertenkarte), the AHV/AVS card, and payslips.

| | |
|---|---|
| Country | Switzerland (Schweiz / Suisse / Svizzera), ISO 3166 code `CH` |
| Identifier | Swiss Social Security Number (AHV/AVS Number) |
| Native name | AHV-Nummer / Numéro AVS |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/schweiz_ahv_nummer.h` and `src/schweiz_ahv_nummer.c` into your project, or build the static library:

```sh
make            # build/libschweiz_ahv_nummer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "schweiz_ahv_nummer.h"`.

## Quick start

```c
#include "schweiz_ahv_nummer.h"

/* A well-formed value passes. */
schweiz_ahv_nummer_validate("756.9217.0769.85"); /* SCHWEIZ_AHV_NUMMER_OK */
schweiz_ahv_nummer_is_valid("756.9217.0769.85"); /* true */

/* A malformed value fails with the rule it broke. */
schweiz_ahv_nummer_validate("§56.9217.0769.85"); /* SCHWEIZ_AHV_NUMMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "schweiz_ahv_nummer.h"

void example_validate(void) {
    const char *typed = "756.9217.0769.85";
    if (schweiz_ahv_nummer_validate(typed) == SCHWEIZ_AHV_NUMMER_OK) {
        /* Accept the value. */
    }
    assert(schweiz_ahv_nummer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "schweiz_ahv_nummer.h"

static const char *message(schweiz_ahv_nummer_result result) {
    switch (result) {
    case SCHWEIZ_AHV_NUMMER_OK:
        return "";
    case SCHWEIZ_AHV_NUMMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SCHWEIZ_AHV_NUMMER_LENGTH:
        return "This number has the wrong number of characters.";
    case SCHWEIZ_AHV_NUMMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SCHWEIZ_AHV_NUMMER_DATE:
        return "The date of birth in this number is not a real date.";
    case SCHWEIZ_AHV_NUMMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(schweiz_ahv_nummer_validate("§56.9217.0769.85")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "schweiz_ahv_nummer.h"

void example_parse(void) {
    schweiz_ahv_nummer_value id;
    if (schweiz_ahv_nummer_parse("756.9217.0769.85", &id) == SCHWEIZ_AHV_NUMMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "7569217076985") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "schweiz_ahv_nummer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = schweiz_ahv_nummer_compact("756.9217.0769.85", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "7569217076985") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "schweiz_ahv_nummer.h"

void example_many(void) {
    const char *inputs[] = {"756.9217.0769.85", "§56.9217.0769.85", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (schweiz_ahv_nummer_is_valid(inputs[i])) {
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
#include "schweiz_ahv_nummer.h"

void example_describe(void) {
    schweiz_ahv_nummer_result result = schweiz_ahv_nummer_validate("§56.9217.0769.85");
    assert(result == SCHWEIZ_AHV_NUMMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(schweiz_ahv_nummer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `756.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_OK` |
| `756.9217.0769.84` | `SCHWEIZ_AHV_NUMMER_CHECKSUM` |
| `757.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_STRUCTURE` |
| `756.9217.0769.8` | `SCHWEIZ_AHV_NUMMER_LENGTH` |
| `756.9217.0769.8x` | `SCHWEIZ_AHV_NUMMER_CHARACTERS` |
| `756.9217.0706.00` | `SCHWEIZ_AHV_NUMMER_OK` |
| `755.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_STRUCTURE` |
| `§56.9217.0769.85` | `SCHWEIZ_AHV_NUMMER_CHARACTERS` |

## Format

Thirteen digits, displayed as 756.NNNN.NNNN.NN, always beginning with the country prefix 756. It is a valid EAN-13 barcode number: the final digit is an EAN-13 check digit computed over the twelve preceding digits (alternating-position weights of 1 and 3). Replaced the old 11-digit AHV card number on 1 July 2008.

## Validation rules

Thirteen digits starting 756, the last an EAN-13 check digit (weights 1 and 3 alternately).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SCHWEIZ_AHV_NUMMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `756.9217.0769.8x` |
| `SCHWEIZ_AHV_NUMMER_LENGTH` | too few or too many characters once separators are removed | `756.9217.0769.8` |
| `SCHWEIZ_AHV_NUMMER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `757.9217.0769.85` |
| `SCHWEIZ_AHV_NUMMER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `756.9217.0769.84` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `schweiz_ahv_nummer_result schweiz_ahv_nummer_validate(const char *value)` | Check a value: `SCHWEIZ_AHV_NUMMER_OK`, or the kind of the first rule it broke. |
| `bool schweiz_ahv_nummer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t schweiz_ahv_nummer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `schweiz_ahv_nummer_validate_n`, `schweiz_ahv_nummer_is_valid_n`, `schweiz_ahv_nummer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `schweiz_ahv_nummer_result schweiz_ahv_nummer_parse(const char *value, schweiz_ahv_nummer_value *out)` | Validate and keep the compact form in a `schweiz_ahv_nummer_value`. |
| `const char *schweiz_ahv_nummer_describe(schweiz_ahv_nummer_result result)` | A short description of the rule, which never contains any part of the input. |
| `schweiz_ahv_nummer_result` | `SCHWEIZ_AHV_NUMMER_OK` (0), `SCHWEIZ_AHV_NUMMER_CHARACTERS`, `SCHWEIZ_AHV_NUMMER_LENGTH`, `SCHWEIZ_AHV_NUMMER_CHECKSUM`, `SCHWEIZ_AHV_NUMMER_DATE`, `SCHWEIZ_AHV_NUMMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SCHWEIZ_AHV_NUMMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `schweiz_ahv_nummer_` or `SCHWEIZ_AHV_NUMMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/schweiz_ahv_nummer.h`.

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
- **Same as Rust.** Results match the Rust crate `schweiz-ahv-nummer` for every input.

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

- [Data codes for Switzerland#Social security number](https://en.wikipedia.org/wiki/Data_codes_for_Switzerland)
- [Specification](spec/index.md)
- Lily Design System `schweiz-ahv-nummer-input` and `schweiz-ahv-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
