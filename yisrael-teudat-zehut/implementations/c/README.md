# yisrael-teudat-zehut-with-c

Validate the **Israeli Identity Number** of **Israel** — תעודת זהות (Teudat Zehut) (ישראל (Yisrael)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`yisrael-teudat-zehut`](https://github.com/publicprojects-io/yisrael-teudat-zehut/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10. Every resident registers with a Kupat Cholim (statutory health fund) against this number.

**Where to find it:** Printed on the Teudat Zehut identity card and required to register with a Kupat Cholim (health fund) under Israel's National Health Insurance Law.

| | |
|---|---|
| Country | Israel (ישראל (Yisrael)), ISO 3166 code `IL` |
| Identifier | Israeli Identity Number |
| Native name | תעודת זהות (Teudat Zehut) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/yisrael_teudat_zehut.h` and `src/yisrael_teudat_zehut.c` into your project, or build the static library:

```sh
make            # build/libyisrael_teudat_zehut.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "yisrael_teudat_zehut.h"`.

## Quick start

```c
#include "yisrael_teudat_zehut.h"

/* A well-formed value passes. */
yisrael_teudat_zehut_validate("000000018"); /* YISRAEL_TEUDAT_ZEHUT_OK */
yisrael_teudat_zehut_is_valid("000000018"); /* true */

/* A malformed value fails with the rule it broke. */
yisrael_teudat_zehut_validate("§00000018"); /* YISRAEL_TEUDAT_ZEHUT_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "yisrael_teudat_zehut.h"

void example_validate(void) {
    const char *typed = "000000018";
    if (yisrael_teudat_zehut_validate(typed) == YISRAEL_TEUDAT_ZEHUT_OK) {
        /* Accept the value. */
    }
    assert(yisrael_teudat_zehut_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "yisrael_teudat_zehut.h"

static const char *message(yisrael_teudat_zehut_result result) {
    switch (result) {
    case YISRAEL_TEUDAT_ZEHUT_OK:
        return "";
    case YISRAEL_TEUDAT_ZEHUT_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case YISRAEL_TEUDAT_ZEHUT_LENGTH:
        return "This number has the wrong number of characters.";
    case YISRAEL_TEUDAT_ZEHUT_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case YISRAEL_TEUDAT_ZEHUT_DATE:
        return "The date of birth in this number is not a real date.";
    case YISRAEL_TEUDAT_ZEHUT_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(yisrael_teudat_zehut_validate("§00000018")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "yisrael_teudat_zehut.h"

void example_parse(void) {
    yisrael_teudat_zehut_value id;
    if (yisrael_teudat_zehut_parse("000000018", &id) == YISRAEL_TEUDAT_ZEHUT_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "000000018") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "yisrael_teudat_zehut.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = yisrael_teudat_zehut_compact("000000018", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "000000018") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "yisrael_teudat_zehut.h"

void example_many(void) {
    const char *inputs[] = {"000000018", "§00000018", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (yisrael_teudat_zehut_is_valid(inputs[i])) {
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
#include "yisrael_teudat_zehut.h"

void example_describe(void) {
    yisrael_teudat_zehut_result result = yisrael_teudat_zehut_validate("§00000018");
    assert(result == YISRAEL_TEUDAT_ZEHUT_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(yisrael_teudat_zehut_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `000000018` | `YISRAEL_TEUDAT_ZEHUT_OK` |
| `123456782` | `YISRAEL_TEUDAT_ZEHUT_OK` |
| `123456783` | `YISRAEL_TEUDAT_ZEHUT_CHECKSUM` |
| `18` | `YISRAEL_TEUDAT_ZEHUT_LENGTH` |
| `12345678x` | `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` |
| `000000019` | `YISRAEL_TEUDAT_ZEHUT_CHECKSUM` |
| `§00000018` | `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` |

## Format

Nine digits (left-padded with zeros when shorter), with the ninth a Luhn (Modulus-10) check digit: digits alternate between weights of 1 and 2 from the left, any doubled product over 9 has its own two digits summed, and the total must be a multiple of 10.

## Validation rules

Nine digits (a shorter number is not padded): the digits times 1 2 1 2 ..., each product's digits added, the total divisible by 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `YISRAEL_TEUDAT_ZEHUT_LENGTH` | too few or too many characters once separators are removed | `18` |
| `YISRAEL_TEUDAT_ZEHUT_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `yisrael_teudat_zehut_result yisrael_teudat_zehut_validate(const char *value)` | Check a value: `YISRAEL_TEUDAT_ZEHUT_OK`, or the kind of the first rule it broke. |
| `bool yisrael_teudat_zehut_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t yisrael_teudat_zehut_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `yisrael_teudat_zehut_validate_n`, `yisrael_teudat_zehut_is_valid_n`, `yisrael_teudat_zehut_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `yisrael_teudat_zehut_result yisrael_teudat_zehut_parse(const char *value, yisrael_teudat_zehut_value *out)` | Validate and keep the compact form in a `yisrael_teudat_zehut_value`. |
| `const char *yisrael_teudat_zehut_describe(yisrael_teudat_zehut_result result)` | A short description of the rule, which never contains any part of the input. |
| `yisrael_teudat_zehut_result` | `YISRAEL_TEUDAT_ZEHUT_OK` (0), `YISRAEL_TEUDAT_ZEHUT_CHARACTERS`, `YISRAEL_TEUDAT_ZEHUT_LENGTH`, `YISRAEL_TEUDAT_ZEHUT_CHECKSUM`, `YISRAEL_TEUDAT_ZEHUT_DATE`, `YISRAEL_TEUDAT_ZEHUT_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `YISRAEL_TEUDAT_ZEHUT_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `yisrael_teudat_zehut_` or `YISRAEL_TEUDAT_ZEHUT_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/yisrael_teudat_zehut.h`.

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
- **Same as Rust.** Results match the Rust crate `yisrael-teudat-zehut` for every input.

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

- [Israeli identity card](https://en.wikipedia.org/wiki/Israeli_identity_card)
- [Specification](spec/index.md)
- Lily Design System `yisrael-teudat-zehut-input` and `yisrael-teudat-zehut-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
