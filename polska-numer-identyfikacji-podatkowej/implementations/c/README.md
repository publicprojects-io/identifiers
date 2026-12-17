# polska-numer-identyfikacji-podatkowej-with-c

Validate the **Tax Identification Number (NIP)** of **Poland** — Numer Identyfikacji Podatkowej (NIP) (Polska) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`polska-numer-identyfikacji-podatkowej`](https://github.com/publicprojects-io/polska-numer-identyfikacji-podatkowej/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten numeric digits with a Modulus-11 weighted check digit, used by investment firms and the tax administration to identify a person or organisation for tax purposes.

**Where to find it:** NIP confirmation document, tax forms (PIT, including the PIT-8 issued by investment firms), invoices, and contracts.

| | |
|---|---|
| Country | Poland (Polska), ISO 3166 code `PL` |
| Identifier | Tax Identification Number (NIP) |
| Native name | Numer Identyfikacji Podatkowej (NIP) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/polska_numer_identyfikacji_podatkowej.h` and `src/polska_numer_identyfikacji_podatkowej.c` into your project, or build the static library:

```sh
make            # build/libpolska_numer_identyfikacji_podatkowej.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "polska_numer_identyfikacji_podatkowej.h"`.

## Quick start

```c
#include "polska_numer_identyfikacji_podatkowej.h"

/* A well-formed value passes. */
polska_numer_identyfikacji_podatkowej_validate("123-456-32-18"); /* POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK */
polska_numer_identyfikacji_podatkowej_is_valid("123-456-32-18"); /* true */

/* A malformed value fails with the rule it broke. */
polska_numer_identyfikacji_podatkowej_validate("§23-456-32-18"); /* POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "polska_numer_identyfikacji_podatkowej.h"

void example_validate(void) {
    const char *typed = "123-456-32-18";
    if (polska_numer_identyfikacji_podatkowej_validate(typed) == POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK) {
        /* Accept the value. */
    }
    assert(polska_numer_identyfikacji_podatkowej_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "polska_numer_identyfikacji_podatkowej.h"

static const char *message(polska_numer_identyfikacji_podatkowej_result result) {
    switch (result) {
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK:
        return "";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH:
        return "This number has the wrong number of characters.";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_DATE:
        return "The date of birth in this number is not a real date.";
    case POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(polska_numer_identyfikacji_podatkowej_validate("§23-456-32-18")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "polska_numer_identyfikacji_podatkowej.h"

void example_parse(void) {
    polska_numer_identyfikacji_podatkowej_value id;
    if (polska_numer_identyfikacji_podatkowej_parse("123-456-32-18", &id) == POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1234563218") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "polska_numer_identyfikacji_podatkowej.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = polska_numer_identyfikacji_podatkowej_compact("123-456-32-18", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1234563218") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "polska_numer_identyfikacji_podatkowej.h"

void example_many(void) {
    const char *inputs[] = {"123-456-32-18", "§23-456-32-18", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (polska_numer_identyfikacji_podatkowej_is_valid(inputs[i])) {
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
#include "polska_numer_identyfikacji_podatkowej.h"

void example_describe(void) {
    polska_numer_identyfikacji_podatkowej_result result = polska_numer_identyfikacji_podatkowej_validate("§23-456-32-18");
    assert(result == POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(polska_numer_identyfikacji_podatkowej_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123-456-32-18` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` |
| `526-025-02-74` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` |
| `526-025-02` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH` |
| `0234563218` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM` |
| `§23-456-32-18` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS` |

## Format

10 numeric digits used for tax identification.

## Validation rules

Ten digits, the tenth the first nine times 6 5 7 2 3 4 5 6 7 modulo 11 (10 is never issued).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§23-456-32-18` |
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH` | too few or too many characters once separators are removed | `526-025-02` |
| `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `0234563218` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `polska_numer_identyfikacji_podatkowej_result polska_numer_identyfikacji_podatkowej_validate(const char *value)` | Check a value: `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK`, or the kind of the first rule it broke. |
| `bool polska_numer_identyfikacji_podatkowej_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t polska_numer_identyfikacji_podatkowej_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `polska_numer_identyfikacji_podatkowej_validate_n`, `polska_numer_identyfikacji_podatkowej_is_valid_n`, `polska_numer_identyfikacji_podatkowej_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `polska_numer_identyfikacji_podatkowej_result polska_numer_identyfikacji_podatkowej_parse(const char *value, polska_numer_identyfikacji_podatkowej_value *out)` | Validate and keep the compact form in a `polska_numer_identyfikacji_podatkowej_value`. |
| `const char *polska_numer_identyfikacji_podatkowej_describe(polska_numer_identyfikacji_podatkowej_result result)` | A short description of the rule, which never contains any part of the input. |
| `polska_numer_identyfikacji_podatkowej_result` | `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_OK` (0), `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS`, `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_LENGTH`, `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHECKSUM`, `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_DATE`, `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `polska_numer_identyfikacji_podatkowej_` or `POLSKA_NUMER_IDENTYFIKACJI_PODATKOWEJ_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/polska_numer_identyfikacji_podatkowej.h`.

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
- **Same as Rust.** Results match the Rust crate `polska-numer-identyfikacji-podatkowej` for every input.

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

- [National identification number — Poland](https://en.wikipedia.org/wiki/National_identification_number#Poland)
- [Specification](spec/index.md)
- Lily Design System `polska-numer-identyfikacji-podatkowej-input` and `polska-numer-identyfikacji-podatkowej-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
