# turkiye-tc-kimlik-numarasi-with-c

Validate the **Turkish Republic Identity Number** of **Turkey** — T.C. Kimlik Numarası (Türkiye) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`turkiye-tc-kimlik-numarasi`](https://github.com/publicprojects-io/turkiye-tc-kimlik-numarasi/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

**Where to find it:** Printed on the Turkish national identity card (T.C. Kimlik Kartı) and required to register with SGK (Sosyal Güvenlik Kurumu), Turkey's Social Security Institution, for health coverage.

| | |
|---|---|
| Country | Turkey (Türkiye), ISO 3166 code `TR` |
| Identifier | Turkish Republic Identity Number |
| Native name | T.C. Kimlik Numarası |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/turkiye_tc_kimlik_numarasi.h` and `src/turkiye_tc_kimlik_numarasi.c` into your project, or build the static library:

```sh
make            # build/libturkiye_tc_kimlik_numarasi.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "turkiye_tc_kimlik_numarasi.h"`.

## Quick start

```c
#include "turkiye_tc_kimlik_numarasi.h"

/* A well-formed value passes. */
turkiye_tc_kimlik_numarasi_validate("10000000146"); /* TURKIYE_TC_KIMLIK_NUMARASI_OK */
turkiye_tc_kimlik_numarasi_is_valid("10000000146"); /* true */

/* A malformed value fails with the rule it broke. */
turkiye_tc_kimlik_numarasi_validate("§0000000146"); /* TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "turkiye_tc_kimlik_numarasi.h"

void example_validate(void) {
    const char *typed = "10000000146";
    if (turkiye_tc_kimlik_numarasi_validate(typed) == TURKIYE_TC_KIMLIK_NUMARASI_OK) {
        /* Accept the value. */
    }
    assert(turkiye_tc_kimlik_numarasi_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "turkiye_tc_kimlik_numarasi.h"

static const char *message(turkiye_tc_kimlik_numarasi_result result) {
    switch (result) {
    case TURKIYE_TC_KIMLIK_NUMARASI_OK:
        return "";
    case TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case TURKIYE_TC_KIMLIK_NUMARASI_LENGTH:
        return "This number has the wrong number of characters.";
    case TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case TURKIYE_TC_KIMLIK_NUMARASI_DATE:
        return "The date of birth in this number is not a real date.";
    case TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(turkiye_tc_kimlik_numarasi_validate("§0000000146")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "turkiye_tc_kimlik_numarasi.h"

void example_parse(void) {
    turkiye_tc_kimlik_numarasi_value id;
    if (turkiye_tc_kimlik_numarasi_parse("10000000146", &id) == TURKIYE_TC_KIMLIK_NUMARASI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "10000000146") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "turkiye_tc_kimlik_numarasi.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = turkiye_tc_kimlik_numarasi_compact("10000000146", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "10000000146") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "turkiye_tc_kimlik_numarasi.h"

void example_many(void) {
    const char *inputs[] = {"10000000146", "§0000000146", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (turkiye_tc_kimlik_numarasi_is_valid(inputs[i])) {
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
#include "turkiye_tc_kimlik_numarasi.h"

void example_describe(void) {
    turkiye_tc_kimlik_numarasi_result result = turkiye_tc_kimlik_numarasi_validate("§0000000146");
    assert(result == TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(turkiye_tc_kimlik_numarasi_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_OK` |
| `1234567890` | `TURKIYE_TC_KIMLIK_NUMARASI_LENGTH` |
| `1234567890x` | `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` |
| `00000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE` |
| `20000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM` |
| `§0000000146` | `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` |

## Format

Eleven digits, the first never zero. The tenth digit is the units digit of ((sum of digits 1,3,5,7,9) × 7) plus ((sum of digits 2,4,6,8) × 9); the eleventh digit is the units digit of the sum of the first ten digits. The eleventh digit is always even.

## Validation rules

Eleven digits, the first not 0. The tenth digit is ((sum of digits 1, 3, 5, 7, 9) times 7 minus (sum of digits 2, 4, 6, 8)) modulo 10; the eleventh is the sum of the first ten modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `1234567890x` |
| `TURKIYE_TC_KIMLIK_NUMARASI_LENGTH` | too few or too many characters once separators are removed | `1234567890` |
| `TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `00000000146` |
| `TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `20000000146` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `turkiye_tc_kimlik_numarasi_result turkiye_tc_kimlik_numarasi_validate(const char *value)` | Check a value: `TURKIYE_TC_KIMLIK_NUMARASI_OK`, or the kind of the first rule it broke. |
| `bool turkiye_tc_kimlik_numarasi_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t turkiye_tc_kimlik_numarasi_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `turkiye_tc_kimlik_numarasi_validate_n`, `turkiye_tc_kimlik_numarasi_is_valid_n`, `turkiye_tc_kimlik_numarasi_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `turkiye_tc_kimlik_numarasi_result turkiye_tc_kimlik_numarasi_parse(const char *value, turkiye_tc_kimlik_numarasi_value *out)` | Validate and keep the compact form in a `turkiye_tc_kimlik_numarasi_value`. |
| `const char *turkiye_tc_kimlik_numarasi_describe(turkiye_tc_kimlik_numarasi_result result)` | A short description of the rule, which never contains any part of the input. |
| `turkiye_tc_kimlik_numarasi_result` | `TURKIYE_TC_KIMLIK_NUMARASI_OK` (0), `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS`, `TURKIYE_TC_KIMLIK_NUMARASI_LENGTH`, `TURKIYE_TC_KIMLIK_NUMARASI_CHECKSUM`, `TURKIYE_TC_KIMLIK_NUMARASI_DATE`, `TURKIYE_TC_KIMLIK_NUMARASI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `TURKIYE_TC_KIMLIK_NUMARASI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `turkiye_tc_kimlik_numarasi_` or `TURKIYE_TC_KIMLIK_NUMARASI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/turkiye_tc_kimlik_numarasi.h`.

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
- **Same as Rust.** Results match the Rust crate `turkiye-tc-kimlik-numarasi` for every input.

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

- [Turkish Identification Number](https://en.wikipedia.org/wiki/Turkish_Identification_Number)
- [Specification](spec/index.md)
- Lily Design System `turkiye-tc-kimlik-numarasi-input` and `turkiye-tc-kimlik-numarasi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
