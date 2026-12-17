# prathet-thai-lek-prajam-tua-prachachon-with-c

Validate the **National Identification Number** of **Thailand** — เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) (ประเทศไทย (Prathet Thai)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`prathet-thai-lek-prajam-tua-prachachon`](https://github.com/publicprojects-io/prathet-thai-lek-prajam-tua-prachachon/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

**Where to find it:** Printed on the Thai National ID Card (บัตรประจำตัวประชาชน) and required to register for the Universal Coverage Scheme (the "Gold Card"), Thailand's national health-insurance system.

| | |
|---|---|
| Country | Thailand (ประเทศไทย (Prathet Thai)), ISO 3166 code `TH` |
| Identifier | National Identification Number |
| Native name | เลขประจำตัวประชาชน (Lek Prajam Tua Prachachon) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/prathet_thai_lek_prajam_tua_prachachon.h` and `src/prathet_thai_lek_prajam_tua_prachachon.c` into your project, or build the static library:

```sh
make            # build/libprathet_thai_lek_prajam_tua_prachachon.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "prathet_thai_lek_prajam_tua_prachachon.h"`.

## Quick start

```c
#include "prathet_thai_lek_prajam_tua_prachachon.h"

/* A well-formed value passes. */
prathet_thai_lek_prajam_tua_prachachon_validate("1-1017-00203-51-4"); /* PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK */
prathet_thai_lek_prajam_tua_prachachon_is_valid("1-1017-00203-51-4"); /* true */

/* A malformed value fails with the rule it broke. */
prathet_thai_lek_prajam_tua_prachachon_validate("§-1017-00203-51-4"); /* PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "prathet_thai_lek_prajam_tua_prachachon.h"

void example_validate(void) {
    const char *typed = "1-1017-00203-51-4";
    if (prathet_thai_lek_prajam_tua_prachachon_validate(typed) == PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK) {
        /* Accept the value. */
    }
    assert(prathet_thai_lek_prajam_tua_prachachon_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "prathet_thai_lek_prajam_tua_prachachon.h"

static const char *message(prathet_thai_lek_prajam_tua_prachachon_result result) {
    switch (result) {
    case PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK:
        return "";
    case PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH:
        return "This number has the wrong number of characters.";
    case PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_DATE:
        return "The date of birth in this number is not a real date.";
    case PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(prathet_thai_lek_prajam_tua_prachachon_validate("§-1017-00203-51-4")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "prathet_thai_lek_prajam_tua_prachachon.h"

void example_parse(void) {
    prathet_thai_lek_prajam_tua_prachachon_value id;
    if (prathet_thai_lek_prajam_tua_prachachon_parse("1-1017-00203-51-4", &id) == PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1101700203514") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "prathet_thai_lek_prajam_tua_prachachon.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = prathet_thai_lek_prajam_tua_prachachon_compact("1-1017-00203-51-4", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1101700203514") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "prathet_thai_lek_prajam_tua_prachachon.h"

void example_many(void) {
    const char *inputs[] = {"1-1017-00203-51-4", "§-1017-00203-51-4", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (prathet_thai_lek_prajam_tua_prachachon_is_valid(inputs[i])) {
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
#include "prathet_thai_lek_prajam_tua_prachachon.h"

void example_describe(void) {
    prathet_thai_lek_prajam_tua_prachachon_result result = prathet_thai_lek_prajam_tua_prachachon_validate("§-1017-00203-51-4");
    assert(result == PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(prathet_thai_lek_prajam_tua_prachachon_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1-1017-00203-51-4` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` |
| `1-1017-00207-03-0` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` |
| `1-1017-00207-03` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH` |
| `0101700203514` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM` |
| `§-1017-00203-51-4` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS` |

## Format

Thirteen digits. Digit 1 denotes registration category; digits 2-5 denote the district/province office of registration; digits 6-10 form a serial number; digits 11-12 are a sequence number; digit 13 is a Modulus-11 check digit computed over the first twelve digits.

## Validation rules

Thirteen digits, the last (11 minus the first twelve times 13 down to 2, modulo 11) modulo 10.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§-1017-00203-51-4` |
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH` | too few or too many characters once separators are removed | `1-1017-00207-03` |
| `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101700203514` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `prathet_thai_lek_prajam_tua_prachachon_result prathet_thai_lek_prajam_tua_prachachon_validate(const char *value)` | Check a value: `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK`, or the kind of the first rule it broke. |
| `bool prathet_thai_lek_prajam_tua_prachachon_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t prathet_thai_lek_prajam_tua_prachachon_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `prathet_thai_lek_prajam_tua_prachachon_validate_n`, `prathet_thai_lek_prajam_tua_prachachon_is_valid_n`, `prathet_thai_lek_prajam_tua_prachachon_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `prathet_thai_lek_prajam_tua_prachachon_result prathet_thai_lek_prajam_tua_prachachon_parse(const char *value, prathet_thai_lek_prajam_tua_prachachon_value *out)` | Validate and keep the compact form in a `prathet_thai_lek_prajam_tua_prachachon_value`. |
| `const char *prathet_thai_lek_prajam_tua_prachachon_describe(prathet_thai_lek_prajam_tua_prachachon_result result)` | A short description of the rule, which never contains any part of the input. |
| `prathet_thai_lek_prajam_tua_prachachon_result` | `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_OK` (0), `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS`, `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_LENGTH`, `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHECKSUM`, `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_DATE`, `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `prathet_thai_lek_prajam_tua_prachachon_` or `PRATHET_THAI_LEK_PRAJAM_TUA_PRACHACHON_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/prathet_thai_lek_prajam_tua_prachachon.h`.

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
- **Same as Rust.** Results match the Rust crate `prathet-thai-lek-prajam-tua-prachachon` for every input.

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

- [Thai identity card](https://en.wikipedia.org/wiki/Thai_identity_card)
- [Specification](spec/index.md)
- Lily Design System `prathet-thai-lek-prajam-tua-prachachon-input` and `prathet-thai-lek-prajam-tua-prachachon-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
