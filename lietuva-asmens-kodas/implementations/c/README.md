# lietuva-asmens-kodas-with-c

Validate the **Personal Code** of **Lithuania** — Asmens kodas (AK) (Lietuva) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`lietuva-asmens-kodas`](https://github.com/publicprojects-io/lietuva-asmens-kodas/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits in the form GYYMMDDNNNC: G encodes sex and century of birth (3/5 for men born in the 20th/21st century, 4/6 for women born in the 20th/21st century); YYMMDD is the date of birth; NNN is a serial number; and C is a Modulus-11 check digit.

**Where to find it:** Lithuanian ID card (Asmens tapatybės kortelė), passport, driving licence, residence permit, and most government correspondence.

| | |
|---|---|
| Country | Lithuania (Lietuva), ISO 3166 code `LT` |
| Identifier | Personal Code |
| Native name | Asmens kodas (AK) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/lietuva_asmens_kodas.h` and `src/lietuva_asmens_kodas.c` into your project, or build the static library:

```sh
make            # build/liblietuva_asmens_kodas.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "lietuva_asmens_kodas.h"`.

## Quick start

```c
#include "lietuva_asmens_kodas.h"

/* A well-formed value passes. */
lietuva_asmens_kodas_validate("33309240064"); /* LIETUVA_ASMENS_KODAS_OK */
lietuva_asmens_kodas_is_valid("33309240064"); /* true */

/* A malformed value fails with the rule it broke. */
lietuva_asmens_kodas_validate("§3309240064"); /* LIETUVA_ASMENS_KODAS_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "lietuva_asmens_kodas.h"

void example_validate(void) {
    const char *typed = "33309240064";
    if (lietuva_asmens_kodas_validate(typed) == LIETUVA_ASMENS_KODAS_OK) {
        /* Accept the value. */
    }
    assert(lietuva_asmens_kodas_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "lietuva_asmens_kodas.h"

static const char *message(lietuva_asmens_kodas_result result) {
    switch (result) {
    case LIETUVA_ASMENS_KODAS_OK:
        return "";
    case LIETUVA_ASMENS_KODAS_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case LIETUVA_ASMENS_KODAS_LENGTH:
        return "This number has the wrong number of characters.";
    case LIETUVA_ASMENS_KODAS_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case LIETUVA_ASMENS_KODAS_DATE:
        return "The date of birth in this number is not a real date.";
    case LIETUVA_ASMENS_KODAS_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(lietuva_asmens_kodas_validate("§3309240064")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "lietuva_asmens_kodas.h"

void example_parse(void) {
    lietuva_asmens_kodas_value id;
    if (lietuva_asmens_kodas_parse("33309240064", &id) == LIETUVA_ASMENS_KODAS_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "33309240064") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "lietuva_asmens_kodas.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = lietuva_asmens_kodas_compact("33309240064", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "33309240064") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "lietuva_asmens_kodas.h"

void example_many(void) {
    const char *inputs[] = {"33309240064", "§3309240064", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (lietuva_asmens_kodas_is_valid(inputs[i])) {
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
#include "lietuva_asmens_kodas.h"

void example_describe(void) {
    lietuva_asmens_kodas_result result = lietuva_asmens_kodas_validate("§3309240064");
    assert(result == LIETUVA_ASMENS_KODAS_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(lietuva_asmens_kodas_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `33309240064` | `LIETUVA_ASMENS_KODAS_OK` |
| `39001010841` | `LIETUVA_ASMENS_KODAS_OK` |
| `39001010590` | `LIETUVA_ASMENS_KODAS_OK` |
| `3900101000` | `LIETUVA_ASMENS_KODAS_LENGTH` |
| `3900101000x` | `LIETUVA_ASMENS_KODAS_CHARACTERS` |
| `03309240064` | `LIETUVA_ASMENS_KODAS_STRUCTURE` |
| `33319240064` | `LIETUVA_ASMENS_KODAS_DATE` |
| `13309240064` | `LIETUVA_ASMENS_KODAS_CHECKSUM` |
| `§3309240064` | `LIETUVA_ASMENS_KODAS_CHARACTERS` |

## Format

11 digits in the format GYYMMDDNNNC: G encodes sex and century (4 or 6 women, 3 or 5 men), YYMMDD is the date of birth, NNN is a serial, C is the check digit.

## Validation rules

Eleven digits with the Estonian layout and check: a century-and-sex digit 1 to 6 (1 and 2 for the 1800s, 3 and 4 for the 1900s, 5 and 6 for the 2000s), YYMMDD, a serial, and the same two-pass Modulus-11 check (weights 1 2 3 4 5 6 7 8 9 1, then 3 4 5 6 7 8 9 1 2 3).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `LIETUVA_ASMENS_KODAS_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `3900101000x` |
| `LIETUVA_ASMENS_KODAS_LENGTH` | too few or too many characters once separators are removed | `3900101000` |
| `LIETUVA_ASMENS_KODAS_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `03309240064` |
| `LIETUVA_ASMENS_KODAS_DATE` | the embedded date of birth is not a real calendar date | `33319240064` |
| `LIETUVA_ASMENS_KODAS_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `13309240064` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `lietuva_asmens_kodas_result lietuva_asmens_kodas_validate(const char *value)` | Check a value: `LIETUVA_ASMENS_KODAS_OK`, or the kind of the first rule it broke. |
| `bool lietuva_asmens_kodas_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t lietuva_asmens_kodas_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `lietuva_asmens_kodas_validate_n`, `lietuva_asmens_kodas_is_valid_n`, `lietuva_asmens_kodas_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `lietuva_asmens_kodas_result lietuva_asmens_kodas_parse(const char *value, lietuva_asmens_kodas_value *out)` | Validate and keep the compact form in a `lietuva_asmens_kodas_value`. |
| `const char *lietuva_asmens_kodas_describe(lietuva_asmens_kodas_result result)` | A short description of the rule, which never contains any part of the input. |
| `lietuva_asmens_kodas_result` | `LIETUVA_ASMENS_KODAS_OK` (0), `LIETUVA_ASMENS_KODAS_CHARACTERS`, `LIETUVA_ASMENS_KODAS_LENGTH`, `LIETUVA_ASMENS_KODAS_CHECKSUM`, `LIETUVA_ASMENS_KODAS_DATE`, `LIETUVA_ASMENS_KODAS_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `LIETUVA_ASMENS_KODAS_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `lietuva_asmens_kodas_` or `LIETUVA_ASMENS_KODAS_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/lietuva_asmens_kodas.h`.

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
- **Same as Rust.** Results match the Rust crate `lietuva-asmens-kodas` for every input.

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

- [National identification number — Lithuania](https://en.wikipedia.org/wiki/National_identification_number#Lithuania)
- [Specification](spec/index.md)
- Lily Design System `lietuva-asmens-kodas-input` and `lietuva-asmens-kodas-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
