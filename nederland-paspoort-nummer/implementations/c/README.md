# nederland-paspoort-nummer-with-c

Validate the **National Passport Number** of **Netherlands** — Paspoortnummer (Nederland) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`nederland-paspoort-nummer`](https://github.com/publicprojects-io/nederland-paspoort-nummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine characters: positions 1 and 2 are uppercase letters [A-Z] except O; positions 3–8 are alphanumeric [A-Z][0-9] except O; position 9 is a digit [0-9].

**Where to find it:** Dutch passport (Nederlands paspoort), printed on the data page and in the machine-readable zone.

| | |
|---|---|
| Country | Netherlands (Nederland), ISO 3166 code `NL` |
| Identifier | National Passport Number |
| Native name | Paspoortnummer |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/nederland_paspoort_nummer.h` and `src/nederland_paspoort_nummer.c` into your project, or build the static library:

```sh
make            # build/libnederland_paspoort_nummer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "nederland_paspoort_nummer.h"`.

## Quick start

```c
#include "nederland_paspoort_nummer.h"

/* A well-formed value passes. */
nederland_paspoort_nummer_validate("SPECI2014"); /* NEDERLAND_PASPOORT_NUMMER_OK */
nederland_paspoort_nummer_is_valid("SPECI2014"); /* true */

/* A malformed value fails with the rule it broke. */
nederland_paspoort_nummer_validate("§PECI2014"); /* NEDERLAND_PASPOORT_NUMMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "nederland_paspoort_nummer.h"

void example_validate(void) {
    const char *typed = "SPECI2014";
    if (nederland_paspoort_nummer_validate(typed) == NEDERLAND_PASPOORT_NUMMER_OK) {
        /* Accept the value. */
    }
    assert(nederland_paspoort_nummer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "nederland_paspoort_nummer.h"

static const char *message(nederland_paspoort_nummer_result result) {
    switch (result) {
    case NEDERLAND_PASPOORT_NUMMER_OK:
        return "";
    case NEDERLAND_PASPOORT_NUMMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case NEDERLAND_PASPOORT_NUMMER_LENGTH:
        return "This number has the wrong number of characters.";
    case NEDERLAND_PASPOORT_NUMMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case NEDERLAND_PASPOORT_NUMMER_DATE:
        return "The date of birth in this number is not a real date.";
    case NEDERLAND_PASPOORT_NUMMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(nederland_paspoort_nummer_validate("§PECI2014")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "nederland_paspoort_nummer.h"

void example_parse(void) {
    nederland_paspoort_nummer_value id;
    if (nederland_paspoort_nummer_parse("SPECI2014", &id) == NEDERLAND_PASPOORT_NUMMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "SPECI2014") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "nederland_paspoort_nummer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = nederland_paspoort_nummer_compact("SPECI2014", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "SPECI2014") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "nederland_paspoort_nummer.h"

void example_many(void) {
    const char *inputs[] = {"SPECI2014", "§PECI2014", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (nederland_paspoort_nummer_is_valid(inputs[i])) {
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
#include "nederland_paspoort_nummer.h"

void example_describe(void) {
    nederland_paspoort_nummer_result result = nederland_paspoort_nummer_validate("§PECI2014");
    assert(result == NEDERLAND_PASPOORT_NUMMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(nederland_paspoort_nummer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `SPECI2014` | `NEDERLAND_PASPOORT_NUMMER_OK` |
| `SPOCI2014` | `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` |
| `S1ECI2014` | `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` |
| `SPECI201X` | `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` |
| `SPECI201` | `NEDERLAND_PASPOORT_NUMMER_LENGTH` |
| `§PECI2014` | `NEDERLAND_PASPOORT_NUMMER_CHARACTERS` |

## Format

9 characters: positions 1-2 [A-Z] except 'O', positions 3-8 [A-Z 0-9] except 'O', position 9 [0-9].

## Validation rules

Nine upper-case characters: two letters, six letters or digits, and a digit. The letter O is never used (the digit 0 is). No check digit is published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `NEDERLAND_PASPOORT_NUMMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§PECI2014` |
| `NEDERLAND_PASPOORT_NUMMER_LENGTH` | too few or too many characters once separators are removed | `SPECI201` |
| `NEDERLAND_PASPOORT_NUMMER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `SPOCI2014` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `nederland_paspoort_nummer_result nederland_paspoort_nummer_validate(const char *value)` | Check a value: `NEDERLAND_PASPOORT_NUMMER_OK`, or the kind of the first rule it broke. |
| `bool nederland_paspoort_nummer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t nederland_paspoort_nummer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `nederland_paspoort_nummer_validate_n`, `nederland_paspoort_nummer_is_valid_n`, `nederland_paspoort_nummer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `nederland_paspoort_nummer_result nederland_paspoort_nummer_parse(const char *value, nederland_paspoort_nummer_value *out)` | Validate and keep the compact form in a `nederland_paspoort_nummer_value`. |
| `const char *nederland_paspoort_nummer_describe(nederland_paspoort_nummer_result result)` | A short description of the rule, which never contains any part of the input. |
| `nederland_paspoort_nummer_result` | `NEDERLAND_PASPOORT_NUMMER_OK` (0), `NEDERLAND_PASPOORT_NUMMER_CHARACTERS`, `NEDERLAND_PASPOORT_NUMMER_LENGTH`, `NEDERLAND_PASPOORT_NUMMER_CHECKSUM`, `NEDERLAND_PASPOORT_NUMMER_DATE`, `NEDERLAND_PASPOORT_NUMMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `NEDERLAND_PASPOORT_NUMMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `nederland_paspoort_nummer_` or `NEDERLAND_PASPOORT_NUMMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/nederland_paspoort_nummer.h`.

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
- **Same as Rust.** Results match the Rust crate `nederland-paspoort-nummer` for every input.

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

- [Dutch passport](https://en.wikipedia.org/wiki/Dutch_passport)
- [Specification](spec/index.md)
- Lily Design System `nederland-paspoort-nummer-input` and `nederland-paspoort-nummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
