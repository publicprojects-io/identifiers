# azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-with-c

Validate the **Taxpayer Identification Number (VOEN)** of **Azerbaijan** — Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) (Azərbaycan) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi`](https://github.com/publicprojects-io/azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi/tree/main/implementations/rust): same rules, same results.

## Introduction

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

**Where to find it:** Printed on the taxpayer registration certificate and on invoices, and searchable in the State Tax Service taxpayer register.

| | |
|---|---|
| Country | Azerbaijan (Azərbaycan), ISO 3166 code `AZ` |
| Identifier | Taxpayer Identification Number (VOEN) |
| Native name | Vergi ödəyicisinin eyniləşdirmə nömrəsi (VÖEN) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h` and `src/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.c` into your project, or build the static library:

```sh
make            # build/libazerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"`.

## Quick start

```c
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

/* A well-formed value passes. */
azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate("1400057421"); /* AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK */
azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_is_valid("1400057421"); /* true */

/* A malformed value fails with the rule it broke. */
azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate("§400057421"); /* AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

void example_validate(void) {
    const char *typed = "1400057421";
    if (azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate(typed) == AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK) {
        /* Accept the value. */
    }
    assert(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

static const char *message(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_result result) {
    switch (result) {
    case AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK:
        return "";
    case AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_LENGTH:
        return "This number has the wrong number of characters.";
    case AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_DATE:
        return "The date of birth in this number is not a real date.";
    case AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate("§400057421")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

void example_parse(void) {
    azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_value id;
    if (azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_parse("1400057421", &id) == AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "1400057421") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_compact("1400057421", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "1400057421") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

void example_many(void) {
    const char *inputs[] = {"1400057421", "§400057421", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_is_valid(inputs[i])) {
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
#include "azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h"

void example_describe(void) {
    azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_result result = azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate("§400057421");
    assert(result == AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1400057421` | `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK` |
| `140005742` | `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_LENGTH` |
| `1400057423` | `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_STRUCTURE` |
| `1525855852` | `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK` |
| `§400057421` | `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS` |

## Format

Ten digits issued by the State Tax Service: two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person. Individuals who are not registered taxpayers use their FIN instead.

## Validation rules

Ten digits, the taxpayer identification number (VOEN): two digits for the territorial unit, a six-digit serial, a check digit whose algorithm is not published, and a last digit that is 1 for a legal person and 2 for a natural person.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§400057421` |
| `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_LENGTH` | too few or too many characters once separators are removed | `140005742` |
| `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `1400057423` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_result azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate(const char *value)` | Check a value: `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK`, or the kind of the first rule it broke. |
| `bool azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_validate_n`, `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_is_valid_n`, `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_result azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_parse(const char *value, azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_value *out)` | Validate and keep the compact form in a `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_value`. |
| `const char *azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_describe(azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_result result)` | A short description of the rule, which never contains any part of the input. |
| `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_result` | `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_OK` (0), `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS`, `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_LENGTH`, `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHECKSUM`, `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_DATE`, `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi_` or `AZERBAYCAN_VERGI_ODEYICISININ_EYNILESDIRME_NOMRESI_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/azerbaycan_vergi_odeyicisinin_eynilesdirme_nomresi.h`.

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
- **Same as Rust.** Results match the Rust crate `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi` for every input.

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
- Lily Design System `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-input` and `azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
