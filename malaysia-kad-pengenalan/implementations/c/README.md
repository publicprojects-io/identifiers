# malaysia-kad-pengenalan-with-c

Validate the **MyKad Number (NRIC)** of **Malaysia** — Nombor Kad Pengenalan (MyKad) (Malaysia) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`malaysia-kad-pengenalan`](https://github.com/publicprojects-io/malaysia-kad-pengenalan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

**Where to find it:** Printed on the MyKad identity card, and asked for by hospitals, banks, schools, employers and government services.

| | |
|---|---|
| Country | Malaysia, ISO 3166 code `MY` |
| Identifier | MyKad Number (NRIC) |
| Native name | Nombor Kad Pengenalan (MyKad) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/malaysia_kad_pengenalan.h` and `src/malaysia_kad_pengenalan.c` into your project, or build the static library:

```sh
make            # build/libmalaysia_kad_pengenalan.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "malaysia_kad_pengenalan.h"`.

## Quick start

```c
#include "malaysia_kad_pengenalan.h"

/* A well-formed value passes. */
malaysia_kad_pengenalan_validate("800101-14-5678"); /* MALAYSIA_KAD_PENGENALAN_OK */
malaysia_kad_pengenalan_is_valid("800101-14-5678"); /* true */

/* A malformed value fails with the rule it broke. */
malaysia_kad_pengenalan_validate("§00101-14-5678"); /* MALAYSIA_KAD_PENGENALAN_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "malaysia_kad_pengenalan.h"

void example_validate(void) {
    const char *typed = "800101-14-5678";
    if (malaysia_kad_pengenalan_validate(typed) == MALAYSIA_KAD_PENGENALAN_OK) {
        /* Accept the value. */
    }
    assert(malaysia_kad_pengenalan_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "malaysia_kad_pengenalan.h"

static const char *message(malaysia_kad_pengenalan_result result) {
    switch (result) {
    case MALAYSIA_KAD_PENGENALAN_OK:
        return "";
    case MALAYSIA_KAD_PENGENALAN_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case MALAYSIA_KAD_PENGENALAN_LENGTH:
        return "This number has the wrong number of characters.";
    case MALAYSIA_KAD_PENGENALAN_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case MALAYSIA_KAD_PENGENALAN_DATE:
        return "The date of birth in this number is not a real date.";
    case MALAYSIA_KAD_PENGENALAN_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(malaysia_kad_pengenalan_validate("§00101-14-5678")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "malaysia_kad_pengenalan.h"

void example_parse(void) {
    malaysia_kad_pengenalan_value id;
    if (malaysia_kad_pengenalan_parse("800101-14-5678", &id) == MALAYSIA_KAD_PENGENALAN_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "800101145678") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "malaysia_kad_pengenalan.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = malaysia_kad_pengenalan_compact("800101-14-5678", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "800101145678") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "malaysia_kad_pengenalan.h"

void example_many(void) {
    const char *inputs[] = {"800101-14-5678", "§00101-14-5678", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (malaysia_kad_pengenalan_is_valid(inputs[i])) {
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
#include "malaysia_kad_pengenalan.h"

void example_describe(void) {
    malaysia_kad_pengenalan_result result = malaysia_kad_pengenalan_validate("§00101-14-5678");
    assert(result == MALAYSIA_KAD_PENGENALAN_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(malaysia_kad_pengenalan_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `800101-14-5678` | `MALAYSIA_KAD_PENGENALAN_OK` |
| `801301-14-5678` | `MALAYSIA_KAD_PENGENALAN_DATE` |
| `800431-14-5678` | `MALAYSIA_KAD_PENGENALAN_DATE` |
| `800101-14-567` | `MALAYSIA_KAD_PENGENALAN_LENGTH` |
| `800101-14-567x` | `MALAYSIA_KAD_PENGENALAN_CHARACTERS` |
| `990229-14-5678` | `MALAYSIA_KAD_PENGENALAN_OK` |
| `800230-14-5678` | `MALAYSIA_KAD_PENGENALAN_DATE` |
| `§00101-14-5678` | `MALAYSIA_KAD_PENGENALAN_CHARACTERS` |

## Format

Twelve digits, usually written YYMMDD-PB-NNNG: the date of birth (year, month, day), a two-digit code for the place of birth (a state or a country), and a four-digit serial whose last digit is odd for a male and even for a female. There is no check digit.

## Validation rules

Twelve digits: YYMMDD, a two-digit place code and four more. There is no check digit, so the date (its century is not encoded) is the only rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MALAYSIA_KAD_PENGENALAN_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101-14-567x` |
| `MALAYSIA_KAD_PENGENALAN_LENGTH` | too few or too many characters once separators are removed | `800101-14-567` |
| `MALAYSIA_KAD_PENGENALAN_DATE` | the embedded date of birth is not a real calendar date | `801301-14-5678` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `malaysia_kad_pengenalan_result malaysia_kad_pengenalan_validate(const char *value)` | Check a value: `MALAYSIA_KAD_PENGENALAN_OK`, or the kind of the first rule it broke. |
| `bool malaysia_kad_pengenalan_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t malaysia_kad_pengenalan_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `malaysia_kad_pengenalan_validate_n`, `malaysia_kad_pengenalan_is_valid_n`, `malaysia_kad_pengenalan_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `malaysia_kad_pengenalan_result malaysia_kad_pengenalan_parse(const char *value, malaysia_kad_pengenalan_value *out)` | Validate and keep the compact form in a `malaysia_kad_pengenalan_value`. |
| `const char *malaysia_kad_pengenalan_describe(malaysia_kad_pengenalan_result result)` | A short description of the rule, which never contains any part of the input. |
| `malaysia_kad_pengenalan_result` | `MALAYSIA_KAD_PENGENALAN_OK` (0), `MALAYSIA_KAD_PENGENALAN_CHARACTERS`, `MALAYSIA_KAD_PENGENALAN_LENGTH`, `MALAYSIA_KAD_PENGENALAN_CHECKSUM`, `MALAYSIA_KAD_PENGENALAN_DATE`, `MALAYSIA_KAD_PENGENALAN_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `MALAYSIA_KAD_PENGENALAN_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `malaysia_kad_pengenalan_` or `MALAYSIA_KAD_PENGENALAN_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/malaysia_kad_pengenalan.h`.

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
- **Same as Rust.** Results match the Rust crate `malaysia-kad-pengenalan` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. This scheme publishes no check-digit algorithm, so format rules are all that can be checked.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [MyKad](https://en.wikipedia.org/wiki/MyKad)
- [Specification](spec/index.md)
- Lily Design System `malaysia-kad-pengenalan-input` and `malaysia-kad-pengenalan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
