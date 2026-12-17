# viet-nam-can-cuoc-cong-dan-with-c

Validate the **Citizen Identification Number (CCCD)** of **Viet Nam** — Số căn cước công dân (CCCD) (Việt Nam) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`viet-nam-can-cuoc-cong-dan`](https://github.com/publicprojects-io/viet-nam-can-cuoc-cong-dan/tree/main/implementations/rust): same rules, same results.

## Introduction

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

**Where to find it:** Printed on the Citizen Identity Card (Căn cước công dân), and used for health insurance, banking, tax and government services.

| | |
|---|---|
| Country | Viet Nam (Việt Nam), ISO 3166 code `VN` |
| Identifier | Citizen Identification Number (CCCD) |
| Native name | Số căn cước công dân (CCCD) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/viet_nam_can_cuoc_cong_dan.h` and `src/viet_nam_can_cuoc_cong_dan.c` into your project, or build the static library:

```sh
make            # build/libviet_nam_can_cuoc_cong_dan.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "viet_nam_can_cuoc_cong_dan.h"`.

## Quick start

```c
#include "viet_nam_can_cuoc_cong_dan.h"

/* A well-formed value passes. */
viet_nam_can_cuoc_cong_dan_validate("001 0 80 123456"); /* VIET_NAM_CAN_CUOC_CONG_DAN_OK */
viet_nam_can_cuoc_cong_dan_is_valid("001 0 80 123456"); /* true */

/* A malformed value fails with the rule it broke. */
viet_nam_can_cuoc_cong_dan_validate("§01 0 80 123456"); /* VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "viet_nam_can_cuoc_cong_dan.h"

void example_validate(void) {
    const char *typed = "001 0 80 123456";
    if (viet_nam_can_cuoc_cong_dan_validate(typed) == VIET_NAM_CAN_CUOC_CONG_DAN_OK) {
        /* Accept the value. */
    }
    assert(viet_nam_can_cuoc_cong_dan_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "viet_nam_can_cuoc_cong_dan.h"

static const char *message(viet_nam_can_cuoc_cong_dan_result result) {
    switch (result) {
    case VIET_NAM_CAN_CUOC_CONG_DAN_OK:
        return "";
    case VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH:
        return "This number has the wrong number of characters.";
    case VIET_NAM_CAN_CUOC_CONG_DAN_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case VIET_NAM_CAN_CUOC_CONG_DAN_DATE:
        return "The date of birth in this number is not a real date.";
    case VIET_NAM_CAN_CUOC_CONG_DAN_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(viet_nam_can_cuoc_cong_dan_validate("§01 0 80 123456")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "viet_nam_can_cuoc_cong_dan.h"

void example_parse(void) {
    viet_nam_can_cuoc_cong_dan_value id;
    if (viet_nam_can_cuoc_cong_dan_parse("001 0 80 123456", &id) == VIET_NAM_CAN_CUOC_CONG_DAN_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "001080123456") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "viet_nam_can_cuoc_cong_dan.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = viet_nam_can_cuoc_cong_dan_compact("001 0 80 123456", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "001080123456") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "viet_nam_can_cuoc_cong_dan.h"

void example_many(void) {
    const char *inputs[] = {"001 0 80 123456", "§01 0 80 123456", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (viet_nam_can_cuoc_cong_dan_is_valid(inputs[i])) {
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
#include "viet_nam_can_cuoc_cong_dan.h"

void example_describe(void) {
    viet_nam_can_cuoc_cong_dan_result result = viet_nam_can_cuoc_cong_dan_validate("§01 0 80 123456");
    assert(result == VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(viet_nam_can_cuoc_cong_dan_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `001 0 80 123456` | `VIET_NAM_CAN_CUOC_CONG_DAN_OK` |
| `00108012345` | `VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH` |
| `§01 0 80 123456` | `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS` |

## Format

Twelve digits: a three-digit code for the province or country of registration, one digit for gender and century of birth (0 male and 1 female for the 1900s, 2 male and 3 female for the 2000s, and so on in pairs), the last two digits of the year of birth, and six random digits. There is no published check digit.

## Validation rules

Twelve digits: a three-digit province or country code, a sex-and-century digit, the last two digits of the year of birth, and six random digits. No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§01 0 80 123456` |
| `VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH` | too few or too many characters once separators are removed | `00108012345` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `viet_nam_can_cuoc_cong_dan_result viet_nam_can_cuoc_cong_dan_validate(const char *value)` | Check a value: `VIET_NAM_CAN_CUOC_CONG_DAN_OK`, or the kind of the first rule it broke. |
| `bool viet_nam_can_cuoc_cong_dan_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t viet_nam_can_cuoc_cong_dan_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `viet_nam_can_cuoc_cong_dan_validate_n`, `viet_nam_can_cuoc_cong_dan_is_valid_n`, `viet_nam_can_cuoc_cong_dan_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `viet_nam_can_cuoc_cong_dan_result viet_nam_can_cuoc_cong_dan_parse(const char *value, viet_nam_can_cuoc_cong_dan_value *out)` | Validate and keep the compact form in a `viet_nam_can_cuoc_cong_dan_value`. |
| `const char *viet_nam_can_cuoc_cong_dan_describe(viet_nam_can_cuoc_cong_dan_result result)` | A short description of the rule, which never contains any part of the input. |
| `viet_nam_can_cuoc_cong_dan_result` | `VIET_NAM_CAN_CUOC_CONG_DAN_OK` (0), `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS`, `VIET_NAM_CAN_CUOC_CONG_DAN_LENGTH`, `VIET_NAM_CAN_CUOC_CONG_DAN_CHECKSUM`, `VIET_NAM_CAN_CUOC_CONG_DAN_DATE`, `VIET_NAM_CAN_CUOC_CONG_DAN_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `VIET_NAM_CAN_CUOC_CONG_DAN_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `viet_nam_can_cuoc_cong_dan_` or `VIET_NAM_CAN_CUOC_CONG_DAN_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/viet_nam_can_cuoc_cong_dan.h`.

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
- **Same as Rust.** Results match the Rust crate `viet-nam-can-cuoc-cong-dan` for every input.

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

- [Vietnamese identity card](https://en.wikipedia.org/wiki/Vietnamese_identity_card)
- [Specification](spec/index.md)
- Lily Design System `viet-nam-can-cuoc-cong-dan-input` and `viet-nam-can-cuoc-cong-dan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
