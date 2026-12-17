# united-kingdom-national-insurance-number-with-c

Validate the **National Insurance Number (NINO)** of **United Kingdom** in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`united-kingdom-national-insurance-number`](https://github.com/publicprojects-io/united-kingdom-national-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Two prefix letters, six digits, and one suffix letter (always A, B, C, or D). Example: AB123456A. The letters D, F, I, Q, U, and V are not used as either of the first two letters of the prefix; O is not used as the second letter. Administrative prefixes used internally by HMRC and DWP (OO, CR, FY, MW, NC, PP, PZ, TN) are not valid NINOs.

**Where to find it:** Plastic National Insurance card (legacy), letters from HMRC or DWP, payslips, form P60, tax returns, and the HMRC personal tax account.

| | |
|---|---|
| Country | United Kingdom, ISO 3166 code `GB` |
| Identifier | National Insurance Number (NINO) |
| Native name | National Insurance Number (NINO) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/united_kingdom_national_insurance_number.h` and `src/united_kingdom_national_insurance_number.c` into your project, or build the static library:

```sh
make            # build/libunited_kingdom_national_insurance_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "united_kingdom_national_insurance_number.h"`.

## Quick start

```c
#include "united_kingdom_national_insurance_number.h"

/* A well-formed value passes. */
united_kingdom_national_insurance_number_validate("AB 12 34 56 C"); /* UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK */
united_kingdom_national_insurance_number_is_valid("AB 12 34 56 C"); /* true */

/* A malformed value fails with the rule it broke. */
united_kingdom_national_insurance_number_validate("§B 12 34 56 C"); /* UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "united_kingdom_national_insurance_number.h"

void example_validate(void) {
    const char *typed = "AB 12 34 56 C";
    if (united_kingdom_national_insurance_number_validate(typed) == UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(united_kingdom_national_insurance_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "united_kingdom_national_insurance_number.h"

static const char *message(united_kingdom_national_insurance_number_result result) {
    switch (result) {
    case UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK:
        return "";
    case UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(united_kingdom_national_insurance_number_validate("§B 12 34 56 C")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "united_kingdom_national_insurance_number.h"

void example_parse(void) {
    united_kingdom_national_insurance_number_value id;
    if (united_kingdom_national_insurance_number_parse("AB 12 34 56 C", &id) == UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "AB123456C") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "united_kingdom_national_insurance_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = united_kingdom_national_insurance_number_compact("AB 12 34 56 C", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "AB123456C") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "united_kingdom_national_insurance_number.h"

void example_many(void) {
    const char *inputs[] = {"AB 12 34 56 C", "§B 12 34 56 C", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (united_kingdom_national_insurance_number_is_valid(inputs[i])) {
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
#include "united_kingdom_national_insurance_number.h"

void example_describe(void) {
    united_kingdom_national_insurance_number_result result = united_kingdom_national_insurance_number_validate("§B 12 34 56 C");
    assert(result == UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(united_kingdom_national_insurance_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `AB 12 34 56 C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` |
| `JG103759A` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` |
| `DA123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `AO123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `BG123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `ZZ123456C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `AB123456E` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` |
| `AB12345C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH` |
| `AB123456A` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` |
| `§B 12 34 56 C` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS` |

## Format

two prefix letters, six digits, and a suffix letter (A, B, C, or D) — e.g. AB123456A; the letters D, F, I, Q, U, V and the prefix-2 letter O are excluded.

## Validation rules

Two letters, six digits and a suffix letter A to D, in upper case. It has no check digit; the rules are the prefix letters (neither D, F, I, Q, U or V; the second also not O) and the prefixes BG, GB, KN, NK, NT, TN and ZZ, which are never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§B 12 34 56 C` |
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH` | too few or too many characters once separators are removed | `AB12345C` |
| `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `DA123456C` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `united_kingdom_national_insurance_number_result united_kingdom_national_insurance_number_validate(const char *value)` | Check a value: `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool united_kingdom_national_insurance_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t united_kingdom_national_insurance_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `united_kingdom_national_insurance_number_validate_n`, `united_kingdom_national_insurance_number_is_valid_n`, `united_kingdom_national_insurance_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `united_kingdom_national_insurance_number_result united_kingdom_national_insurance_number_parse(const char *value, united_kingdom_national_insurance_number_value *out)` | Validate and keep the compact form in a `united_kingdom_national_insurance_number_value`. |
| `const char *united_kingdom_national_insurance_number_describe(united_kingdom_national_insurance_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `united_kingdom_national_insurance_number_result` | `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_OK` (0), `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS`, `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_LENGTH`, `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHECKSUM`, `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_DATE`, `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `united_kingdom_national_insurance_number_` or `UNITED_KINGDOM_NATIONAL_INSURANCE_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/united_kingdom_national_insurance_number.h`.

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
- **Same as Rust.** Results match the Rust crate `united-kingdom-national-insurance-number` for every input.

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

- [National Insurance number](https://en.wikipedia.org/wiki/National_Insurance_number)
- [Specification](spec/index.md)
- Lily Design System `united-kingdom-national-insurance-number-input` and `united-kingdom-national-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
