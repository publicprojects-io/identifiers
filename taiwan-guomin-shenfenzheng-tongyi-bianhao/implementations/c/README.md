# taiwan-guomin-shenfenzheng-tongyi-bianhao-with-c

Validate the **National Identification Card Number** of **Taiwan** — 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) (臺灣 (Táiwān)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`taiwan-guomin-shenfenzheng-tongyi-bianhao`](https://github.com/publicprojects-io/taiwan-guomin-shenfenzheng-tongyi-bianhao/tree/main/implementations/rust): same rules, same results.

## Introduction

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

**Where to find it:** Printed on the National Identification Card (國民身分證) and used for National Health Insurance, banking, tax filing and household registration.

| | |
|---|---|
| Country | Taiwan (臺灣 (Táiwān)), ISO 3166 code `TW` |
| Identifier | National Identification Card Number |
| Native name | 國民身分證統一編號 (Guómín Shēnfènzhèng Tǒngyī Biānhào) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/taiwan_guomin_shenfenzheng_tongyi_bianhao.h` and `src/taiwan_guomin_shenfenzheng_tongyi_bianhao.c` into your project, or build the static library:

```sh
make            # build/libtaiwan_guomin_shenfenzheng_tongyi_bianhao.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"`.

## Quick start

```c
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

/* A well-formed value passes. */
taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("A123456789"); /* TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK */
taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid("A123456789"); /* true */

/* A malformed value fails with the rule it broke. */
taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789"); /* TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_validate(void) {
    const char *typed = "A123456789";
    if (taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(typed) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK) {
        /* Accept the value. */
    }
    assert(taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

static const char *message(taiwan_guomin_shenfenzheng_tongyi_bianhao_result result) {
    switch (result) {
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK:
        return "";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH:
        return "This number has the wrong number of characters.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_DATE:
        return "The date of birth in this number is not a real date.";
    case TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_parse(void) {
    taiwan_guomin_shenfenzheng_tongyi_bianhao_value id;
    if (taiwan_guomin_shenfenzheng_tongyi_bianhao_parse("A123456789", &id) == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "A123456789") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = taiwan_guomin_shenfenzheng_tongyi_bianhao_compact("A123456789", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "A123456789") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_many(void) {
    const char *inputs[] = {"A123456789", "§123456789", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(inputs[i])) {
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
#include "taiwan_guomin_shenfenzheng_tongyi_bianhao.h"

void example_describe(void) {
    taiwan_guomin_shenfenzheng_tongyi_bianhao_result result = taiwan_guomin_shenfenzheng_tongyi_bianhao_validate("§123456789");
    assert(result == TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456789` | `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK` |
| `A12345678` | `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH` |
| `0123456789` | `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE` |
| `B123456789` | `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM` |
| `§123456789` | `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS` |

## Format

One uppercase letter for the household-registration office, then nine digits. The first digit is 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.

## Validation rules

A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§123456789` |
| `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH` | too few or too many characters once separators are removed | `A12345678` |
| `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0123456789` |
| `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `B123456789` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `taiwan_guomin_shenfenzheng_tongyi_bianhao_result taiwan_guomin_shenfenzheng_tongyi_bianhao_validate(const char *value)` | Check a value: `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK`, or the kind of the first rule it broke. |
| `bool taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t taiwan_guomin_shenfenzheng_tongyi_bianhao_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `taiwan_guomin_shenfenzheng_tongyi_bianhao_validate_n`, `taiwan_guomin_shenfenzheng_tongyi_bianhao_is_valid_n`, `taiwan_guomin_shenfenzheng_tongyi_bianhao_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `taiwan_guomin_shenfenzheng_tongyi_bianhao_result taiwan_guomin_shenfenzheng_tongyi_bianhao_parse(const char *value, taiwan_guomin_shenfenzheng_tongyi_bianhao_value *out)` | Validate and keep the compact form in a `taiwan_guomin_shenfenzheng_tongyi_bianhao_value`. |
| `const char *taiwan_guomin_shenfenzheng_tongyi_bianhao_describe(taiwan_guomin_shenfenzheng_tongyi_bianhao_result result)` | A short description of the rule, which never contains any part of the input. |
| `taiwan_guomin_shenfenzheng_tongyi_bianhao_result` | `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_OK` (0), `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS`, `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_LENGTH`, `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHECKSUM`, `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_DATE`, `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `taiwan_guomin_shenfenzheng_tongyi_bianhao_` or `TAIWAN_GUOMIN_SHENFENZHENG_TONGYI_BIANHAO_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/taiwan_guomin_shenfenzheng_tongyi_bianhao.h`.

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
- **Same as Rust.** Results match the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao` for every input.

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

- [National identification card (Taiwan)](https://en.wikipedia.org/wiki/National_identification_card_(Taiwan))
- [Specification](spec/index.md)
- Lily Design System `taiwan-guomin-shenfenzheng-tongyi-bianhao-input` and `taiwan-guomin-shenfenzheng-tongyi-bianhao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
