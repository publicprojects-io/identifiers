# mongol-registriin-dugaar-with-c

Validate the **Civil Registration Number** of **Mongolia** — Регистрийн дугаар (Registriin dugaar) (Монгол Улс (Mongol Uls)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`mongol-registriin-dugaar`](https://github.com/publicprojects-io/mongol-registriin-dugaar/tree/main/implementations/rust): same rules, same results.

## Introduction

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

**Where to find it:** Printed on the Mongolian citizen identity card, passport and birth certificate, and on tax receipts.

| | |
|---|---|
| Country | Mongolia (Монгол Улс (Mongol Uls)), ISO 3166 code `MN` |
| Identifier | Civil Registration Number |
| Native name | Регистрийн дугаар (Registriin dugaar) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/mongol_registriin_dugaar.h` and `src/mongol_registriin_dugaar.c` into your project, or build the static library:

```sh
make            # build/libmongol_registriin_dugaar.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "mongol_registriin_dugaar.h"`.

## Quick start

```c
#include "mongol_registriin_dugaar.h"

/* A well-formed value passes. */
mongol_registriin_dugaar_validate("УБ90010112"); /* MONGOL_REGISTRIIN_DUGAAR_OK */
mongol_registriin_dugaar_is_valid("УБ90010112"); /* true */

/* A malformed value fails with the rule it broke. */
mongol_registriin_dugaar_validate("§Б90010112"); /* MONGOL_REGISTRIIN_DUGAAR_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "mongol_registriin_dugaar.h"

void example_validate(void) {
    const char *typed = "УБ90010112";
    if (mongol_registriin_dugaar_validate(typed) == MONGOL_REGISTRIIN_DUGAAR_OK) {
        /* Accept the value. */
    }
    assert(mongol_registriin_dugaar_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "mongol_registriin_dugaar.h"

static const char *message(mongol_registriin_dugaar_result result) {
    switch (result) {
    case MONGOL_REGISTRIIN_DUGAAR_OK:
        return "";
    case MONGOL_REGISTRIIN_DUGAAR_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case MONGOL_REGISTRIIN_DUGAAR_LENGTH:
        return "This number has the wrong number of characters.";
    case MONGOL_REGISTRIIN_DUGAAR_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case MONGOL_REGISTRIIN_DUGAAR_DATE:
        return "The date of birth in this number is not a real date.";
    case MONGOL_REGISTRIIN_DUGAAR_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(mongol_registriin_dugaar_validate("§Б90010112")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "mongol_registriin_dugaar.h"

void example_parse(void) {
    mongol_registriin_dugaar_value id;
    if (mongol_registriin_dugaar_parse("УБ90010112", &id) == MONGOL_REGISTRIIN_DUGAAR_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "УБ90010112") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "mongol_registriin_dugaar.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = mongol_registriin_dugaar_compact("УБ90010112", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "УБ90010112") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "mongol_registriin_dugaar.h"

void example_many(void) {
    const char *inputs[] = {"УБ90010112", "§Б90010112", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (mongol_registriin_dugaar_is_valid(inputs[i])) {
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
#include "mongol_registriin_dugaar.h"

void example_describe(void) {
    mongol_registriin_dugaar_result result = mongol_registriin_dugaar_validate("§Б90010112");
    assert(result == MONGOL_REGISTRIIN_DUGAAR_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(mongol_registriin_dugaar_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `УБ90010112` | `MONGOL_REGISTRIIN_DUGAAR_OK` |
| `УБ9001011` | `MONGOL_REGISTRIIN_DUGAAR_LENGTH` |
| `У190010112` | `MONGOL_REGISTRIIN_DUGAAR_STRUCTURE` |
| `УБ90130112` | `MONGOL_REGISTRIIN_DUGAAR_DATE` |
| `ӨҮ02270934` | `MONGOL_REGISTRIIN_DUGAAR_OK` |
| `уб90010112` | `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` |
| `UB90010112` | `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` |
| `§Б90010112` | `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` |

## Format

Two Mongolian Cyrillic letters for the place of registration, then eight digits: the date of birth as YYMMDD, with 20 added to the month for a birth in 2000 or later, a sex digit (odd male, even female) and a control digit whose algorithm is not published.

## Validation rules

Two Mongolian Cyrillic upper-case letters for the place of registration, then eight digits: the date of birth as YYMMDD (20 is added to the month for a birth in 2000 or later), a sex digit (odd male, even female) and a control digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `уб90010112` |
| `MONGOL_REGISTRIIN_DUGAAR_LENGTH` | too few or too many characters once separators are removed | `УБ9001011` |
| `MONGOL_REGISTRIIN_DUGAAR_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `У190010112` |
| `MONGOL_REGISTRIIN_DUGAAR_DATE` | the embedded date of birth is not a real calendar date | `УБ90130112` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `mongol_registriin_dugaar_result mongol_registriin_dugaar_validate(const char *value)` | Check a value: `MONGOL_REGISTRIIN_DUGAAR_OK`, or the kind of the first rule it broke. |
| `bool mongol_registriin_dugaar_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t mongol_registriin_dugaar_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `mongol_registriin_dugaar_validate_n`, `mongol_registriin_dugaar_is_valid_n`, `mongol_registriin_dugaar_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `mongol_registriin_dugaar_result mongol_registriin_dugaar_parse(const char *value, mongol_registriin_dugaar_value *out)` | Validate and keep the compact form in a `mongol_registriin_dugaar_value`. |
| `const char *mongol_registriin_dugaar_describe(mongol_registriin_dugaar_result result)` | A short description of the rule, which never contains any part of the input. |
| `mongol_registriin_dugaar_result` | `MONGOL_REGISTRIIN_DUGAAR_OK` (0), `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS`, `MONGOL_REGISTRIIN_DUGAAR_LENGTH`, `MONGOL_REGISTRIIN_DUGAAR_CHECKSUM`, `MONGOL_REGISTRIIN_DUGAAR_DATE`, `MONGOL_REGISTRIIN_DUGAAR_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `MONGOL_REGISTRIIN_DUGAAR_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `mongol_registriin_dugaar_` or `MONGOL_REGISTRIIN_DUGAAR_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/mongol_registriin_dugaar.h`.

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
- **Same as Rust.** Results match the Rust crate `mongol-registriin-dugaar` for every input.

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

- [National identification number](https://en.wikipedia.org/wiki/National_identification_number)
- [Specification](spec/index.md)
- Lily Design System `mongol-registriin-dugaar-input` and `mongol-registriin-dugaar-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
