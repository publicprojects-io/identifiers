# belgique-numero-de-registre-national-with-c

Validate the **National Register Number (NRN)** of **Belgium** — Numéro de Registre National / Rijksregisternummer (NRN) (Belgique / België / Belgien) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`belgique-numero-de-registre-national`](https://github.com/publicprojects-io/belgique-numero-de-registre-national/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (YYMMDD), the next three are a serial ordering number (odd for men, even for women), and the last two are a Modulus-97 check digit.

**Where to find it:** Belgian electronic identity card (eID), SIS social-security card, passport, residence permit, and tax/health correspondence.

| | |
|---|---|
| Country | Belgium (Belgique / België / Belgien), ISO 3166 code `BE` |
| Identifier | National Register Number (NRN) |
| Native name | Numéro de Registre National / Rijksregisternummer (NRN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/belgique_numero_de_registre_national.h` and `src/belgique_numero_de_registre_national.c` into your project, or build the static library:

```sh
make            # build/libbelgique_numero_de_registre_national.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "belgique_numero_de_registre_national.h"`.

## Quick start

```c
#include "belgique_numero_de_registre_national.h"

/* A well-formed value passes. */
belgique_numero_de_registre_national_validate("85.07.30-033.28"); /* BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK */
belgique_numero_de_registre_national_is_valid("85.07.30-033.28"); /* true */

/* A malformed value fails with the rule it broke. */
belgique_numero_de_registre_national_validate("§5.07.30-033.28"); /* BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "belgique_numero_de_registre_national.h"

void example_validate(void) {
    const char *typed = "85.07.30-033.28";
    if (belgique_numero_de_registre_national_validate(typed) == BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK) {
        /* Accept the value. */
    }
    assert(belgique_numero_de_registre_national_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "belgique_numero_de_registre_national.h"

static const char *message(belgique_numero_de_registre_national_result result) {
    switch (result) {
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK:
        return "";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH:
        return "This number has the wrong number of characters.";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE:
        return "The date of birth in this number is not a real date.";
    case BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(belgique_numero_de_registre_national_validate("§5.07.30-033.28")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "belgique_numero_de_registre_national.h"

void example_parse(void) {
    belgique_numero_de_registre_national_value id;
    if (belgique_numero_de_registre_national_parse("85.07.30-033.28", &id) == BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "85073003328") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "belgique_numero_de_registre_national.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = belgique_numero_de_registre_national_compact("85.07.30-033.28", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "85073003328") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "belgique_numero_de_registre_national.h"

void example_many(void) {
    const char *inputs[] = {"85.07.30-033.28", "§5.07.30-033.28", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (belgique_numero_de_registre_national_is_valid(inputs[i])) {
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
#include "belgique_numero_de_registre_national.h"

void example_describe(void) {
    belgique_numero_de_registre_national_result result = belgique_numero_de_registre_national_validate("§5.07.30-033.28");
    assert(result == BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(belgique_numero_de_registre_national_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `85.07.30-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.07.30-033.29` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM` |
| `85.19.30-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` |
| `85.07.32-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` |
| `85.07.30-000.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE` |
| `85.07.30-033.2` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH` |
| `85.07.30-033.2x` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` |
| `20.01.01-001.37` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `00.01.01-001.05` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.27.30-033.71` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.47.30-033.17` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.00.00-001.38` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` |
| `85.13.01-001.00` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` |
| `85.07.30-000.61` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE` |
| `§5.07.30-033.28` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` |

## Format

11 digits where the first 6 are the date of birth (YYMMDD), the next 3 are an ordering number (uneven for men, even for women) and the last 2 a check digit.

## Validation rules

Eleven digits: YYMMDD, a three-digit serial (odd for men, even for women), and a two-digit check equal to 97 minus the first nine digits modulo 97, computed with a leading 2 for someone born in 2000 or later. The century is not written, so both are tried. A month or day of 00 is allowed for an unknown birth date; a month of 20 to 32 or 40 to 52 is a bis number. A serial of 000 is never issued.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `85.07.30-033.2x` |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH` | too few or too many characters once separators are removed | `85.07.30-033.2` |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE` | the embedded date of birth is not a real calendar date | `85.19.30-033.28` |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `85.07.30-000.28` |
| `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `85.07.30-033.29` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `belgique_numero_de_registre_national_result belgique_numero_de_registre_national_validate(const char *value)` | Check a value: `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK`, or the kind of the first rule it broke. |
| `bool belgique_numero_de_registre_national_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t belgique_numero_de_registre_national_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `belgique_numero_de_registre_national_validate_n`, `belgique_numero_de_registre_national_is_valid_n`, `belgique_numero_de_registre_national_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `belgique_numero_de_registre_national_result belgique_numero_de_registre_national_parse(const char *value, belgique_numero_de_registre_national_value *out)` | Validate and keep the compact form in a `belgique_numero_de_registre_national_value`. |
| `const char *belgique_numero_de_registre_national_describe(belgique_numero_de_registre_national_result result)` | A short description of the rule, which never contains any part of the input. |
| `belgique_numero_de_registre_national_result` | `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_OK` (0), `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS`, `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_LENGTH`, `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHECKSUM`, `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_DATE`, `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `belgique_numero_de_registre_national_` or `BELGIQUE_NUMERO_DE_REGISTRE_NATIONAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/belgique_numero_de_registre_national.h`.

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
- **Same as Rust.** Results match the Rust crate `belgique-numero-de-registre-national` for every input.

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

- [National identification number — Belgium](https://en.wikipedia.org/wiki/National_identification_number#Belgium)
- [Specification](spec/index.md)
- Lily Design System `belgique-numero-de-registre-national-input` and `belgique-numero-de-registre-national-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
