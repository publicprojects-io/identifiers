# south-africa-identity-number-with-c

Validate the **South African Identity Number** of **South Africa** in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`south-africa-identity-number`](https://github.com/publicprojects-io/south-africa-identity-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

**Where to find it:** Printed on the South African Smart ID Card / green bar-coded ID book, and required to register for both public (NHI-track) and private medical aid schemes.

| | |
|---|---|
| Country | South Africa, ISO 3166 code `ZA` |
| Identifier | South African Identity Number |
| Native name | South African Identity Number |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/south_africa_identity_number.h` and `src/south_africa_identity_number.c` into your project, or build the static library:

```sh
make            # build/libsouth_africa_identity_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "south_africa_identity_number.h"`.

## Quick start

```c
#include "south_africa_identity_number.h"

/* A well-formed value passes. */
south_africa_identity_number_validate("8001015009087"); /* SOUTH_AFRICA_IDENTITY_NUMBER_OK */
south_africa_identity_number_is_valid("8001015009087"); /* true */

/* A malformed value fails with the rule it broke. */
south_africa_identity_number_validate("§001015009087"); /* SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "south_africa_identity_number.h"

void example_validate(void) {
    const char *typed = "8001015009087";
    if (south_africa_identity_number_validate(typed) == SOUTH_AFRICA_IDENTITY_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(south_africa_identity_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "south_africa_identity_number.h"

static const char *message(south_africa_identity_number_result result) {
    switch (result) {
    case SOUTH_AFRICA_IDENTITY_NUMBER_OK:
        return "";
    case SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SOUTH_AFRICA_IDENTITY_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(south_africa_identity_number_validate("§001015009087")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "south_africa_identity_number.h"

void example_parse(void) {
    south_africa_identity_number_value id;
    if (south_africa_identity_number_parse("8001015009087", &id) == SOUTH_AFRICA_IDENTITY_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "8001015009087") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "south_africa_identity_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = south_africa_identity_number_compact("8001015009087", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "8001015009087") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "south_africa_identity_number.h"

void example_many(void) {
    const char *inputs[] = {"8001015009087", "§001015009087", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (south_africa_identity_number_is_valid(inputs[i])) {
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
#include "south_africa_identity_number.h"

void example_describe(void) {
    south_africa_identity_number_result result = south_africa_identity_number_validate("§001015009087");
    assert(result == SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(south_africa_identity_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `8001015009087` | `SOUTH_AFRICA_IDENTITY_NUMBER_OK` |
| `8001015009086` | `SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM` |
| `8013015009087` | `SOUTH_AFRICA_IDENTITY_NUMBER_DATE` |
| `800101500908` | `SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH` |
| `800101500908x` | `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` |
| `8001015009287` | `SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE` |
| `§001015009087` | `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` |

## Format

Thirteen digits in the form YYMMDDSSSSCAZ: the first six encode date of birth; the next four encode sex (0000-4999 female, 5000-9999 male); the eleventh digit encodes citizenship status (0 citizen, 1 permanent resident, 2 refugee); the twelfth is a legacy field fixed at 8 on modern cards; the thirteenth is a Luhn (Modulus-10) check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a four-digit sequence, a citizenship digit (0 or 1), a further digit, and a Luhn check digit.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `800101500908x` |
| `SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH` | too few or too many characters once separators are removed | `800101500908` |
| `SOUTH_AFRICA_IDENTITY_NUMBER_DATE` | the embedded date of birth is not a real calendar date | `8013015009087` |
| `SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `8001015009287` |
| `SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `8001015009086` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `south_africa_identity_number_result south_africa_identity_number_validate(const char *value)` | Check a value: `SOUTH_AFRICA_IDENTITY_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool south_africa_identity_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t south_africa_identity_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `south_africa_identity_number_validate_n`, `south_africa_identity_number_is_valid_n`, `south_africa_identity_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `south_africa_identity_number_result south_africa_identity_number_parse(const char *value, south_africa_identity_number_value *out)` | Validate and keep the compact form in a `south_africa_identity_number_value`. |
| `const char *south_africa_identity_number_describe(south_africa_identity_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `south_africa_identity_number_result` | `SOUTH_AFRICA_IDENTITY_NUMBER_OK` (0), `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS`, `SOUTH_AFRICA_IDENTITY_NUMBER_LENGTH`, `SOUTH_AFRICA_IDENTITY_NUMBER_CHECKSUM`, `SOUTH_AFRICA_IDENTITY_NUMBER_DATE`, `SOUTH_AFRICA_IDENTITY_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SOUTH_AFRICA_IDENTITY_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `south_africa_identity_number_` or `SOUTH_AFRICA_IDENTITY_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/south_africa_identity_number.h`.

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
- **Same as Rust.** Results match the Rust crate `south-africa-identity-number` for every input.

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

- [South African identity card](https://en.wikipedia.org/wiki/South_African_identity_card)
- [Specification](spec/index.md)
- Lily Design System `south-africa-identity-number-input` and `south-africa-identity-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
