# italia-codice-fiscale-with-c

Validate the **Italian Fiscal Code (CF)** of **Italy** — Codice Fiscale (CF) (Italia) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`italia-codice-fiscale`](https://github.com/publicprojects-io/italia-codice-fiscale/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3 letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40 for women), place of birth (4-character Belfiore code), and a final check letter. Example: RSSMRA62B25E205I.

**Where to find it:** Codice Fiscale paper card or Tessera Sanitaria (national health-service card), which carries the fiscal code on a magnetic stripe.

| | |
|---|---|
| Country | Italy (Italia), ISO 3166 code `IT` |
| Identifier | Italian Fiscal Code (CF) |
| Native name | Codice Fiscale (CF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/italia_codice_fiscale.h` and `src/italia_codice_fiscale.c` into your project, or build the static library:

```sh
make            # build/libitalia_codice_fiscale.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "italia_codice_fiscale.h"`.

## Quick start

```c
#include "italia_codice_fiscale.h"

/* A well-formed value passes. */
italia_codice_fiscale_validate("RSSMRA85T10A562S"); /* ITALIA_CODICE_FISCALE_OK */
italia_codice_fiscale_is_valid("RSSMRA85T10A562S"); /* true */

/* A malformed value fails with the rule it broke. */
italia_codice_fiscale_validate("§SSMRA85T10A562S"); /* ITALIA_CODICE_FISCALE_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "italia_codice_fiscale.h"

void example_validate(void) {
    const char *typed = "RSSMRA85T10A562S";
    if (italia_codice_fiscale_validate(typed) == ITALIA_CODICE_FISCALE_OK) {
        /* Accept the value. */
    }
    assert(italia_codice_fiscale_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "italia_codice_fiscale.h"

static const char *message(italia_codice_fiscale_result result) {
    switch (result) {
    case ITALIA_CODICE_FISCALE_OK:
        return "";
    case ITALIA_CODICE_FISCALE_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case ITALIA_CODICE_FISCALE_LENGTH:
        return "This number has the wrong number of characters.";
    case ITALIA_CODICE_FISCALE_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case ITALIA_CODICE_FISCALE_DATE:
        return "The date of birth in this number is not a real date.";
    case ITALIA_CODICE_FISCALE_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(italia_codice_fiscale_validate("§SSMRA85T10A562S")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "italia_codice_fiscale.h"

void example_parse(void) {
    italia_codice_fiscale_value id;
    if (italia_codice_fiscale_parse("RSSMRA85T10A562S", &id) == ITALIA_CODICE_FISCALE_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "RSSMRA85T10A562S") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "italia_codice_fiscale.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = italia_codice_fiscale_compact("RSSMRA85T10A562S", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "RSSMRA85T10A562S") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "italia_codice_fiscale.h"

void example_many(void) {
    const char *inputs[] = {"RSSMRA85T10A562S", "§SSMRA85T10A562S", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (italia_codice_fiscale_is_valid(inputs[i])) {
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
#include "italia_codice_fiscale.h"

void example_describe(void) {
    italia_codice_fiscale_result result = italia_codice_fiscale_validate("§SSMRA85T10A562S");
    assert(result == ITALIA_CODICE_FISCALE_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(italia_codice_fiscale_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `RSSMRA85T10A562S` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA85T10A562T` | `ITALIA_CODICE_FISCALE_CHECKSUM` |
| `RSSMRA85F10A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `RSSMRA85T32A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `1SSMRA85T10A562S` | `ITALIA_CODICE_FISCALE_STRUCTURE` |
| `RSSMRA85T10A562` | `ITALIA_CODICE_FISCALE_LENGTH` |
| `rssmra85t10a562s` | `ITALIA_CODICE_FISCALE_CHARACTERS` |
| `RSSMRA62B25E205I` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA62B25E205Y` | `ITALIA_CODICE_FISCALE_CHECKSUM` |
| `RSSMRA85T50A562W` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA85T10A56NH` | `ITALIA_CODICE_FISCALE_OK` |
| `RSSMRA85G10A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `RSSMRA85B70A562S` | `ITALIA_CODICE_FISCALE_DATE` |
| `RSSMRA85T101562S` | `ITALIA_CODICE_FISCALE_STRUCTURE` |
| `§SSMRA85T10A562S` | `ITALIA_CODICE_FISCALE_CHARACTERS` |

## Format

16 alphanumeric characters: 3 from the surname, 3 from the given name, 5 encoding date of birth and sex, 4 encoding place of birth, and 1 check character.

## Validation rules

Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST), the day (plus 40 for a woman), the place code, and a check letter from the odd and even position tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read back before the date is checked.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ITALIA_CODICE_FISCALE_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `rssmra85t10a562s` |
| `ITALIA_CODICE_FISCALE_LENGTH` | too few or too many characters once separators are removed | `RSSMRA85T10A562` |
| `ITALIA_CODICE_FISCALE_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1SSMRA85T10A562S` |
| `ITALIA_CODICE_FISCALE_DATE` | the embedded date of birth is not a real calendar date | `RSSMRA85F10A562S` |
| `ITALIA_CODICE_FISCALE_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `RSSMRA85T10A562T` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `italia_codice_fiscale_result italia_codice_fiscale_validate(const char *value)` | Check a value: `ITALIA_CODICE_FISCALE_OK`, or the kind of the first rule it broke. |
| `bool italia_codice_fiscale_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t italia_codice_fiscale_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `italia_codice_fiscale_validate_n`, `italia_codice_fiscale_is_valid_n`, `italia_codice_fiscale_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `italia_codice_fiscale_result italia_codice_fiscale_parse(const char *value, italia_codice_fiscale_value *out)` | Validate and keep the compact form in a `italia_codice_fiscale_value`. |
| `const char *italia_codice_fiscale_describe(italia_codice_fiscale_result result)` | A short description of the rule, which never contains any part of the input. |
| `italia_codice_fiscale_result` | `ITALIA_CODICE_FISCALE_OK` (0), `ITALIA_CODICE_FISCALE_CHARACTERS`, `ITALIA_CODICE_FISCALE_LENGTH`, `ITALIA_CODICE_FISCALE_CHECKSUM`, `ITALIA_CODICE_FISCALE_DATE`, `ITALIA_CODICE_FISCALE_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `ITALIA_CODICE_FISCALE_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `italia_codice_fiscale_` or `ITALIA_CODICE_FISCALE_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/italia_codice_fiscale.h`.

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
- **Same as Rust.** Results match the Rust crate `italia-codice-fiscale` for every input.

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

- [Italian fiscal code](https://en.wikipedia.org/wiki/Italian_fiscal_code)
- [Specification](spec/index.md)
- Lily Design System `italia-codice-fiscale-input` and `italia-codice-fiscale-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
