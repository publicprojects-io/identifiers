# hong-kong-identity-card-with-c

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/hong_kong_identity_card.h` and `src/hong_kong_identity_card.c` into your project, or build the static library:

```sh
make            # build/libhong_kong_identity_card.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "hong_kong_identity_card.h"`.

## Quick start

```c
#include "hong_kong_identity_card.h"

/* A well-formed value passes. */
hong_kong_identity_card_validate("A123456(3)"); /* HONG_KONG_IDENTITY_CARD_OK */
hong_kong_identity_card_is_valid("A123456(3)"); /* true */

/* A malformed value fails with the rule it broke. */
hong_kong_identity_card_validate("§123456(3)"); /* HONG_KONG_IDENTITY_CARD_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "hong_kong_identity_card.h"

void example_validate(void) {
    const char *typed = "A123456(3)";
    if (hong_kong_identity_card_validate(typed) == HONG_KONG_IDENTITY_CARD_OK) {
        /* Accept the value. */
    }
    assert(hong_kong_identity_card_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "hong_kong_identity_card.h"

static const char *message(hong_kong_identity_card_result result) {
    switch (result) {
    case HONG_KONG_IDENTITY_CARD_OK:
        return "";
    case HONG_KONG_IDENTITY_CARD_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case HONG_KONG_IDENTITY_CARD_LENGTH:
        return "This number has the wrong number of characters.";
    case HONG_KONG_IDENTITY_CARD_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case HONG_KONG_IDENTITY_CARD_DATE:
        return "The date of birth in this number is not a real date.";
    case HONG_KONG_IDENTITY_CARD_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(hong_kong_identity_card_validate("§123456(3)")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "hong_kong_identity_card.h"

void example_parse(void) {
    hong_kong_identity_card_value id;
    if (hong_kong_identity_card_parse("A123456(3)", &id) == HONG_KONG_IDENTITY_CARD_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "A1234563") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "hong_kong_identity_card.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = hong_kong_identity_card_compact("A123456(3)", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "A1234563") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "hong_kong_identity_card.h"

void example_many(void) {
    const char *inputs[] = {"A123456(3)", "§123456(3)", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (hong_kong_identity_card_is_valid(inputs[i])) {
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
#include "hong_kong_identity_card.h"

void example_describe(void) {
    hong_kong_identity_card_result result = hong_kong_identity_card_validate("§123456(3)");
    assert(result == HONG_KONG_IDENTITY_CARD_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(hong_kong_identity_card_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456(3)` | `HONG_KONG_IDENTITY_CARD_OK` |
| `A1234563` | `HONG_KONG_IDENTITY_CARD_OK` |
| `A123456(4)` | `HONG_KONG_IDENTITY_CARD_CHECKSUM` |
| `123456AB(3)` | `HONG_KONG_IDENTITY_CARD_STRUCTURE` |
| `A12345(3)` | `HONG_KONG_IDENTITY_CARD_LENGTH` |
| `a123456(3)` | `HONG_KONG_IDENTITY_CARD_CHARACTERS` |
| `AB123402(A)` | `HONG_KONG_IDENTITY_CARD_OK` |
| `A123404(0)` | `HONG_KONG_IDENTITY_CARD_OK` |
| `ABC12345(6)` | `HONG_KONG_IDENTITY_CARD_STRUCTURE` |
| `A123456(B)` | `HONG_KONG_IDENTITY_CARD_STRUCTURE` |
| `§123456(3)` | `HONG_KONG_IDENTITY_CARD_CHARACTERS` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `HONG_KONG_IDENTITY_CARD_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `HONG_KONG_IDENTITY_CARD_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `HONG_KONG_IDENTITY_CARD_LENGTH` | too few or too many characters once separators are removed | `A12345(3)` |
| `HONG_KONG_IDENTITY_CARD_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `hong_kong_identity_card_result hong_kong_identity_card_validate(const char *value)` | Check a value: `HONG_KONG_IDENTITY_CARD_OK`, or the kind of the first rule it broke. |
| `bool hong_kong_identity_card_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t hong_kong_identity_card_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `hong_kong_identity_card_validate_n`, `hong_kong_identity_card_is_valid_n`, `hong_kong_identity_card_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `hong_kong_identity_card_result hong_kong_identity_card_parse(const char *value, hong_kong_identity_card_value *out)` | Validate and keep the compact form in a `hong_kong_identity_card_value`. |
| `const char *hong_kong_identity_card_describe(hong_kong_identity_card_result result)` | A short description of the rule, which never contains any part of the input. |
| `hong_kong_identity_card_result` | `HONG_KONG_IDENTITY_CARD_OK` (0), `HONG_KONG_IDENTITY_CARD_CHARACTERS`, `HONG_KONG_IDENTITY_CARD_LENGTH`, `HONG_KONG_IDENTITY_CARD_CHECKSUM`, `HONG_KONG_IDENTITY_CARD_DATE`, `HONG_KONG_IDENTITY_CARD_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `HONG_KONG_IDENTITY_CARD_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `hong_kong_identity_card_` or `HONG_KONG_IDENTITY_CARD_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/hong_kong_identity_card.h`.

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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
