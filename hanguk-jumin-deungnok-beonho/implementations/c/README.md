# hanguk-jumin-deungnok-beonho-with-c

Validate the **Resident Registration Number (RRN)** of **South Korea** — 주민등록번호 (Jumin Deungnok Beonho) (한국 (Hanguk)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`hanguk-jumin-deungnok-beonho`](https://github.com/publicprojects-io/hanguk-jumin-deungnok-beonho/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve. Every resident is enrolled in National Health Insurance (NHIS) against this number.

**Where to find it:** Printed on the Resident Registration Card (주민등록증) and required for enrolling in National Health Insurance, banking, and most administrative services.

| | |
|---|---|
| Country | South Korea (한국 (Hanguk)), ISO 3166 code `KR` |
| Identifier | Resident Registration Number (RRN) |
| Native name | 주민등록번호 (Jumin Deungnok Beonho) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/hanguk_jumin_deungnok_beonho.h` and `src/hanguk_jumin_deungnok_beonho.c` into your project, or build the static library:

```sh
make            # build/libhanguk_jumin_deungnok_beonho.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "hanguk_jumin_deungnok_beonho.h"`.

## Quick start

```c
#include "hanguk_jumin_deungnok_beonho.h"

/* A well-formed value passes. */
hanguk_jumin_deungnok_beonho_validate("800101-1234567"); /* HANGUK_JUMIN_DEUNGNOK_BEONHO_OK */
hanguk_jumin_deungnok_beonho_is_valid("800101-1234567"); /* true */

/* A malformed value fails with the rule it broke. */
hanguk_jumin_deungnok_beonho_validate("§00101-1234567"); /* HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "hanguk_jumin_deungnok_beonho.h"

void example_validate(void) {
    const char *typed = "800101-1234567";
    if (hanguk_jumin_deungnok_beonho_validate(typed) == HANGUK_JUMIN_DEUNGNOK_BEONHO_OK) {
        /* Accept the value. */
    }
    assert(hanguk_jumin_deungnok_beonho_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "hanguk_jumin_deungnok_beonho.h"

static const char *message(hanguk_jumin_deungnok_beonho_result result) {
    switch (result) {
    case HANGUK_JUMIN_DEUNGNOK_BEONHO_OK:
        return "";
    case HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH:
        return "This number has the wrong number of characters.";
    case HANGUK_JUMIN_DEUNGNOK_BEONHO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE:
        return "The date of birth in this number is not a real date.";
    case HANGUK_JUMIN_DEUNGNOK_BEONHO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(hanguk_jumin_deungnok_beonho_validate("§00101-1234567")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "hanguk_jumin_deungnok_beonho.h"

void example_parse(void) {
    hanguk_jumin_deungnok_beonho_value id;
    if (hanguk_jumin_deungnok_beonho_parse("800101-1234567", &id) == HANGUK_JUMIN_DEUNGNOK_BEONHO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "8001011234567") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "hanguk_jumin_deungnok_beonho.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = hanguk_jumin_deungnok_beonho_compact("800101-1234567", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "8001011234567") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "hanguk_jumin_deungnok_beonho.h"

void example_many(void) {
    const char *inputs[] = {"800101-1234567", "§00101-1234567", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (hanguk_jumin_deungnok_beonho_is_valid(inputs[i])) {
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
#include "hanguk_jumin_deungnok_beonho.h"

void example_describe(void) {
    hanguk_jumin_deungnok_beonho_result result = hanguk_jumin_deungnok_beonho_validate("§00101-1234567");
    assert(result == HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(hanguk_jumin_deungnok_beonho_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `800101-1234567` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` |
| `000229-3000000` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` |
| `000229-1000000` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE` |
| `800101123456` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH` |
| `§00101-1234567` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS` |

## Format

Thirteen digits, displayed as NNNNNN-NNNNNNN. The first six digits encode date of birth (YYMMDD); the seventh digit encodes sex and birth century; digits eight through eleven encode place of registration; the twelfth is a sequence number; the thirteenth is a Modulus-11 check digit over the preceding twelve.

## Validation rules

Thirteen digits: YYMMDD, a sex-and-century digit (9 and 0 the 1800s; 1, 2, 5 and 6 the 1900s; 3, 4, 7 and 8 the 2000s), and six more. Numbers issued since October 2020 carry no valid check digit, so the old check is not applied: only the date.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§00101-1234567` |
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH` | too few or too many characters once separators are removed | `800101123456` |
| `HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE` | the embedded date of birth is not a real calendar date | `000229-1000000` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `hanguk_jumin_deungnok_beonho_result hanguk_jumin_deungnok_beonho_validate(const char *value)` | Check a value: `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK`, or the kind of the first rule it broke. |
| `bool hanguk_jumin_deungnok_beonho_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t hanguk_jumin_deungnok_beonho_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `hanguk_jumin_deungnok_beonho_validate_n`, `hanguk_jumin_deungnok_beonho_is_valid_n`, `hanguk_jumin_deungnok_beonho_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `hanguk_jumin_deungnok_beonho_result hanguk_jumin_deungnok_beonho_parse(const char *value, hanguk_jumin_deungnok_beonho_value *out)` | Validate and keep the compact form in a `hanguk_jumin_deungnok_beonho_value`. |
| `const char *hanguk_jumin_deungnok_beonho_describe(hanguk_jumin_deungnok_beonho_result result)` | A short description of the rule, which never contains any part of the input. |
| `hanguk_jumin_deungnok_beonho_result` | `HANGUK_JUMIN_DEUNGNOK_BEONHO_OK` (0), `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS`, `HANGUK_JUMIN_DEUNGNOK_BEONHO_LENGTH`, `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHECKSUM`, `HANGUK_JUMIN_DEUNGNOK_BEONHO_DATE`, `HANGUK_JUMIN_DEUNGNOK_BEONHO_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `HANGUK_JUMIN_DEUNGNOK_BEONHO_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `hanguk_jumin_deungnok_beonho_` or `HANGUK_JUMIN_DEUNGNOK_BEONHO_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/hanguk_jumin_deungnok_beonho.h`.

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
- **Same as Rust.** Results match the Rust crate `hanguk-jumin-deungnok-beonho` for every input.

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

- [Resident registration number](https://en.wikipedia.org/wiki/Resident_registration_number)
- [Specification](spec/index.md)
- Lily Design System `hanguk-jumin-deungnok-beonho-input` and `hanguk-jumin-deungnok-beonho-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
