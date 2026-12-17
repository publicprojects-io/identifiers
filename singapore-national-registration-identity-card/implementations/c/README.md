# singapore-national-registration-identity-card-with-c

Validate the **National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)** of **Singapore** in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`singapore-national-registration-identity-card`](https://github.com/publicprojects-io/singapore-national-registration-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

**Where to find it:** Printed on the pink (citizen), blue (permanent resident), or FIN-series NRIC/employment/work-pass card, and required to enrol in Singapore's MediSave/MediShield Life national health schemes.

| | |
|---|---|
| Country | Singapore, ISO 3166 code `SG` |
| Identifier | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Native name | National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/singapore_national_registration_identity_card.h` and `src/singapore_national_registration_identity_card.c` into your project, or build the static library:

```sh
make            # build/libsingapore_national_registration_identity_card.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "singapore_national_registration_identity_card.h"`.

## Quick start

```c
#include "singapore_national_registration_identity_card.h"

/* A well-formed value passes. */
singapore_national_registration_identity_card_validate("S1234567D"); /* SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK */
singapore_national_registration_identity_card_is_valid("S1234567D"); /* true */

/* A malformed value fails with the rule it broke. */
singapore_national_registration_identity_card_validate("§1234567D"); /* SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "singapore_national_registration_identity_card.h"

void example_validate(void) {
    const char *typed = "S1234567D";
    if (singapore_national_registration_identity_card_validate(typed) == SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK) {
        /* Accept the value. */
    }
    assert(singapore_national_registration_identity_card_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "singapore_national_registration_identity_card.h"

static const char *message(singapore_national_registration_identity_card_result result) {
    switch (result) {
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK:
        return "";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH:
        return "This number has the wrong number of characters.";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_DATE:
        return "The date of birth in this number is not a real date.";
    case SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(singapore_national_registration_identity_card_validate("§1234567D")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "singapore_national_registration_identity_card.h"

void example_parse(void) {
    singapore_national_registration_identity_card_value id;
    if (singapore_national_registration_identity_card_parse("S1234567D", &id) == SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "S1234567D") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "singapore_national_registration_identity_card.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = singapore_national_registration_identity_card_compact("S1234567D", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "S1234567D") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "singapore_national_registration_identity_card.h"

void example_many(void) {
    const char *inputs[] = {"S1234567D", "§1234567D", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (singapore_national_registration_identity_card_is_valid(inputs[i])) {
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
#include "singapore_national_registration_identity_card.h"

void example_describe(void) {
    singapore_national_registration_identity_card_result result = singapore_national_registration_identity_card_validate("§1234567D");
    assert(result == SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(singapore_national_registration_identity_card_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `S1234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `T1234567J` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `F1234567N` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `G1234567X` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` |
| `S1234567` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH` |
| `01234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE` |
| `F1234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM` |
| `§1234567D` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS` |

## Format

One letter (S or T for citizens/permanent residents; F or G for long-term foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and mapping (10 - remainder) through a lookup table to a letter.

## Validation rules

A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1234567D` |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH` | too few or too many characters once separators are removed | `S1234567` |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01234567D` |
| `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `F1234567D` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `singapore_national_registration_identity_card_result singapore_national_registration_identity_card_validate(const char *value)` | Check a value: `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK`, or the kind of the first rule it broke. |
| `bool singapore_national_registration_identity_card_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t singapore_national_registration_identity_card_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `singapore_national_registration_identity_card_validate_n`, `singapore_national_registration_identity_card_is_valid_n`, `singapore_national_registration_identity_card_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `singapore_national_registration_identity_card_result singapore_national_registration_identity_card_parse(const char *value, singapore_national_registration_identity_card_value *out)` | Validate and keep the compact form in a `singapore_national_registration_identity_card_value`. |
| `const char *singapore_national_registration_identity_card_describe(singapore_national_registration_identity_card_result result)` | A short description of the rule, which never contains any part of the input. |
| `singapore_national_registration_identity_card_result` | `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_OK` (0), `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS`, `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_LENGTH`, `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHECKSUM`, `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_DATE`, `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `singapore_national_registration_identity_card_` or `SINGAPORE_NATIONAL_REGISTRATION_IDENTITY_CARD_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/singapore_national_registration_identity_card.h`.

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
- **Same as Rust.** Results match the Rust crate `singapore-national-registration-identity-card` for every input.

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

- [National Registration Identity Card](https://en.wikipedia.org/wiki/National_Registration_Identity_Card)
- [Specification](spec/index.md)
- Lily Design System `singapore-national-registration-identity-card-input` and `singapore-national-registration-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
