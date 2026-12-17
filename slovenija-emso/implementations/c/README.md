# slovenija-emso-with-c

Validate the **Unique Master Citizen Number (EMŠO)** of **Slovenia** — Enotna Matična Številka Občana (EMŠO) (Slovenija) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`slovenija-emso`](https://github.com/publicprojects-io/slovenija-emso/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen digits in the form DDMMYYY-RR-GGGC: seven-digit date of birth (last three digits of the year), a two-digit registry/republic code (50/59 for Slovenia after 18 February 1999, with 10–19 Bosnia and Herzegovina, 20–29 Montenegro, 30–39 Croatia, 40–49 Macedonia, 70–79 Serbia, 80–89 Autonomous Province of Vojvodina, 90–99 Kosovo for pre-1999 issuance), three digits combining sex and serial number (000–499 male, 500–999 female), and a weighted Modulus-11 check digit defined in Article 4 of the Regulation on the way of assigning the personal identification number.

**Where to find it:** Slovenian Personal Identity Card (Osebna izkaznica), passport, birth certificate, and tax records.

| | |
|---|---|
| Country | Slovenia (Slovenija), ISO 3166 code `SI` |
| Identifier | Unique Master Citizen Number (EMŠO) |
| Native name | Enotna Matična Številka Občana (EMŠO) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/slovenija_emso.h` and `src/slovenija_emso.c` into your project, or build the static library:

```sh
make            # build/libslovenija_emso.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "slovenija_emso.h"`.

## Quick start

```c
#include "slovenija_emso.h"

/* A well-formed value passes. */
slovenija_emso_validate("0101006500006"); /* SLOVENIJA_EMSO_OK */
slovenija_emso_is_valid("0101006500006"); /* true */

/* A malformed value fails with the rule it broke. */
slovenija_emso_validate("§101006500006"); /* SLOVENIJA_EMSO_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "slovenija_emso.h"

void example_validate(void) {
    const char *typed = "0101006500006";
    if (slovenija_emso_validate(typed) == SLOVENIJA_EMSO_OK) {
        /* Accept the value. */
    }
    assert(slovenija_emso_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "slovenija_emso.h"

static const char *message(slovenija_emso_result result) {
    switch (result) {
    case SLOVENIJA_EMSO_OK:
        return "";
    case SLOVENIJA_EMSO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SLOVENIJA_EMSO_LENGTH:
        return "This number has the wrong number of characters.";
    case SLOVENIJA_EMSO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SLOVENIJA_EMSO_DATE:
        return "The date of birth in this number is not a real date.";
    case SLOVENIJA_EMSO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(slovenija_emso_validate("§101006500006")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "slovenija_emso.h"

void example_parse(void) {
    slovenija_emso_value id;
    if (slovenija_emso_parse("0101006500006", &id) == SLOVENIJA_EMSO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "0101006500006") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "slovenija_emso.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = slovenija_emso_compact("0101006500006", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "0101006500006") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "slovenija_emso.h"

void example_many(void) {
    const char *inputs[] = {"0101006500006", "§101006500006", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (slovenija_emso_is_valid(inputs[i])) {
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
#include "slovenija_emso.h"

void example_describe(void) {
    slovenija_emso_result result = slovenija_emso_validate("§101006500006");
    assert(result == SLOVENIJA_EMSO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(slovenija_emso_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `0101006500006` | `SLOVENIJA_EMSO_OK` |
| `0101006500007` | `SLOVENIJA_EMSO_CHECKSUM` |
| `3102006500006` | `SLOVENIJA_EMSO_DATE` |
| `010100650000` | `SLOVENIJA_EMSO_LENGTH` |
| `010100650000x` | `SLOVENIJA_EMSO_CHARACTERS` |
| `2902000500004` | `SLOVENIJA_EMSO_OK` |
| `0101006500030` | `SLOVENIJA_EMSO_OK` |
| `0101006500090` | `SLOVENIJA_EMSO_CHECKSUM` |
| `2902900500004` | `SLOVENIJA_EMSO_DATE` |
| `§101006500006` | `SLOVENIJA_EMSO_CHARACTERS` |

## Format

13 digits: the first 7 are the date of birth (DDMMYYY), digits 8-9 the register, 10-12 a sex-and-serial component (000-499 male, 500-999 female), 13 a check digit.

## Validation rules

Thirteen digits: DDMMYYY (a three-digit year, 2000 to 2099 below 100 and 1000 to 1999 above), a two-digit region, a serial, and a check from weights 7 6 5 4 3 2 7 6 5 4 3 2 modulo 11 (11 minus the remainder; 11 gives 0, and 10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SLOVENIJA_EMSO_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `010100650000x` |
| `SLOVENIJA_EMSO_LENGTH` | too few or too many characters once separators are removed | `010100650000` |
| `SLOVENIJA_EMSO_DATE` | the embedded date of birth is not a real calendar date | `3102006500006` |
| `SLOVENIJA_EMSO_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0101006500007` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `slovenija_emso_result slovenija_emso_validate(const char *value)` | Check a value: `SLOVENIJA_EMSO_OK`, or the kind of the first rule it broke. |
| `bool slovenija_emso_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t slovenija_emso_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `slovenija_emso_validate_n`, `slovenija_emso_is_valid_n`, `slovenija_emso_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `slovenija_emso_result slovenija_emso_parse(const char *value, slovenija_emso_value *out)` | Validate and keep the compact form in a `slovenija_emso_value`. |
| `const char *slovenija_emso_describe(slovenija_emso_result result)` | A short description of the rule, which never contains any part of the input. |
| `slovenija_emso_result` | `SLOVENIJA_EMSO_OK` (0), `SLOVENIJA_EMSO_CHARACTERS`, `SLOVENIJA_EMSO_LENGTH`, `SLOVENIJA_EMSO_CHECKSUM`, `SLOVENIJA_EMSO_DATE`, `SLOVENIJA_EMSO_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SLOVENIJA_EMSO_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `slovenija_emso_` or `SLOVENIJA_EMSO_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/slovenija_emso.h`.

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
- **Same as Rust.** Results match the Rust crate `slovenija-emso` for every input.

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

- [Unique Master Citizen Number](https://en.wikipedia.org/wiki/Unique_Master_Citizen_Number)
- [Specification](spec/index.md)
- Lily Design System `slovenija-emso-input` and `slovenija-emso-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
