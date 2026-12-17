# sakartvelo-piradi-nomeri-with-c

Validate the **Personal Number** of **Georgia** — პირადი ნომერი (Piradi nomeri) (საქართველო (Sakartvelo)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`sakartvelo-piradi-nomeri`](https://github.com/publicprojects-io/sakartvelo-piradi-nomeri/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

**Where to find it:** Printed on the Georgian identity card, passport and birth certificate, and used as the tax number by the Revenue Service.

| | |
|---|---|
| Country | Georgia (საქართველო (Sakartvelo)), ISO 3166 code `GE` |
| Identifier | Personal Number |
| Native name | პირადი ნომერი (Piradi nomeri) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/sakartvelo_piradi_nomeri.h` and `src/sakartvelo_piradi_nomeri.c` into your project, or build the static library:

```sh
make            # build/libsakartvelo_piradi_nomeri.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "sakartvelo_piradi_nomeri.h"`.

## Quick start

```c
#include "sakartvelo_piradi_nomeri.h"

/* A well-formed value passes. */
sakartvelo_piradi_nomeri_validate("01001012345"); /* SAKARTVELO_PIRADI_NOMERI_OK */
sakartvelo_piradi_nomeri_is_valid("01001012345"); /* true */

/* A malformed value fails with the rule it broke. */
sakartvelo_piradi_nomeri_validate("§1001012345"); /* SAKARTVELO_PIRADI_NOMERI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "sakartvelo_piradi_nomeri.h"

void example_validate(void) {
    const char *typed = "01001012345";
    if (sakartvelo_piradi_nomeri_validate(typed) == SAKARTVELO_PIRADI_NOMERI_OK) {
        /* Accept the value. */
    }
    assert(sakartvelo_piradi_nomeri_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

static const char *message(sakartvelo_piradi_nomeri_result result) {
    switch (result) {
    case SAKARTVELO_PIRADI_NOMERI_OK:
        return "";
    case SAKARTVELO_PIRADI_NOMERI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SAKARTVELO_PIRADI_NOMERI_LENGTH:
        return "This number has the wrong number of characters.";
    case SAKARTVELO_PIRADI_NOMERI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SAKARTVELO_PIRADI_NOMERI_DATE:
        return "The date of birth in this number is not a real date.";
    case SAKARTVELO_PIRADI_NOMERI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(sakartvelo_piradi_nomeri_validate("§1001012345")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

void example_parse(void) {
    sakartvelo_piradi_nomeri_value id;
    if (sakartvelo_piradi_nomeri_parse("01001012345", &id) == SAKARTVELO_PIRADI_NOMERI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "01001012345") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "sakartvelo_piradi_nomeri.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = sakartvelo_piradi_nomeri_compact("01001012345", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "01001012345") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "sakartvelo_piradi_nomeri.h"

void example_many(void) {
    const char *inputs[] = {"01001012345", "§1001012345", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (sakartvelo_piradi_nomeri_is_valid(inputs[i])) {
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
#include "sakartvelo_piradi_nomeri.h"

void example_describe(void) {
    sakartvelo_piradi_nomeri_result result = sakartvelo_piradi_nomeri_validate("§1001012345");
    assert(result == SAKARTVELO_PIRADI_NOMERI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(sakartvelo_piradi_nomeri_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01001012345` | `SAKARTVELO_PIRADI_NOMERI_OK` |
| `0100101234` | `SAKARTVELO_PIRADI_NOMERI_LENGTH` |
| `§1001012345` | `SAKARTVELO_PIRADI_NOMERI_CHARACTERS` |

## Format

Eleven digits assigned by the Public Service Development Agency: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and digits can be checked. The same number is a citizen's tax identification number.

## Validation rules

Eleven digits, the personal number: an administrative-unit code, a check digit, a territorial-office code and a six-digit serial. It encodes no date of birth or sex, and the check-digit formula is not published, so only the length and the digits are checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SAKARTVELO_PIRADI_NOMERI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1001012345` |
| `SAKARTVELO_PIRADI_NOMERI_LENGTH` | too few or too many characters once separators are removed | `0100101234` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `sakartvelo_piradi_nomeri_result sakartvelo_piradi_nomeri_validate(const char *value)` | Check a value: `SAKARTVELO_PIRADI_NOMERI_OK`, or the kind of the first rule it broke. |
| `bool sakartvelo_piradi_nomeri_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t sakartvelo_piradi_nomeri_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `sakartvelo_piradi_nomeri_validate_n`, `sakartvelo_piradi_nomeri_is_valid_n`, `sakartvelo_piradi_nomeri_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `sakartvelo_piradi_nomeri_result sakartvelo_piradi_nomeri_parse(const char *value, sakartvelo_piradi_nomeri_value *out)` | Validate and keep the compact form in a `sakartvelo_piradi_nomeri_value`. |
| `const char *sakartvelo_piradi_nomeri_describe(sakartvelo_piradi_nomeri_result result)` | A short description of the rule, which never contains any part of the input. |
| `sakartvelo_piradi_nomeri_result` | `SAKARTVELO_PIRADI_NOMERI_OK` (0), `SAKARTVELO_PIRADI_NOMERI_CHARACTERS`, `SAKARTVELO_PIRADI_NOMERI_LENGTH`, `SAKARTVELO_PIRADI_NOMERI_CHECKSUM`, `SAKARTVELO_PIRADI_NOMERI_DATE`, `SAKARTVELO_PIRADI_NOMERI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SAKARTVELO_PIRADI_NOMERI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `sakartvelo_piradi_nomeri_` or `SAKARTVELO_PIRADI_NOMERI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/sakartvelo_piradi_nomeri.h`.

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
- **Same as Rust.** Results match the Rust crate `sakartvelo-piradi-nomeri` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `sakartvelo-piradi-nomeri-input` and `sakartvelo-piradi-nomeri-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
