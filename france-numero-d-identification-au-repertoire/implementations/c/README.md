# france-numero-d-identification-au-repertoire-with-c

Validate the **French Social Security Number (NIR)** of **France** — Numéro d'Identification au Répertoire (NIR) (France) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`france-numero-d-identification-au-repertoire`](https://github.com/publicprojects-io/france-numero-d-identification-au-repertoire/tree/main/implementations/rust): same rules, same results.

## Introduction

Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female), year and month of birth, INSEE département and commune of birth, and a serial number; commonly called the French social security number.

**Where to find it:** Carte Vitale health insurance card, payslips, tax forms, the Ameli health portal, France Connect, and pension correspondence.

| | |
|---|---|
| Country | France, ISO 3166 code `FR` |
| Identifier | French Social Security Number (NIR) |
| Native name | Numéro d'Identification au Répertoire (NIR) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/france_numero_d_identification_au_repertoire.h` and `src/france_numero_d_identification_au_repertoire.c` into your project, or build the static library:

```sh
make            # build/libfrance_numero_d_identification_au_repertoire.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "france_numero_d_identification_au_repertoire.h"`.

## Quick start

```c
#include "france_numero_d_identification_au_repertoire.h"

/* A well-formed value passes. */
france_numero_d_identification_au_repertoire_validate("2 55 08 14 168 025 38"); /* FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK */
france_numero_d_identification_au_repertoire_is_valid("2 55 08 14 168 025 38"); /* true */

/* A malformed value fails with the rule it broke. */
france_numero_d_identification_au_repertoire_validate("§ 55 08 14 168 025 38"); /* FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "france_numero_d_identification_au_repertoire.h"

void example_validate(void) {
    const char *typed = "2 55 08 14 168 025 38";
    if (france_numero_d_identification_au_repertoire_validate(typed) == FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK) {
        /* Accept the value. */
    }
    assert(france_numero_d_identification_au_repertoire_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "france_numero_d_identification_au_repertoire.h"

static const char *message(france_numero_d_identification_au_repertoire_result result) {
    switch (result) {
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK:
        return "";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH:
        return "This number has the wrong number of characters.";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_DATE:
        return "The date of birth in this number is not a real date.";
    case FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(france_numero_d_identification_au_repertoire_validate("§ 55 08 14 168 025 38")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "france_numero_d_identification_au_repertoire.h"

void example_parse(void) {
    france_numero_d_identification_au_repertoire_value id;
    if (france_numero_d_identification_au_repertoire_parse("2 55 08 14 168 025 38", &id) == FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "255081416802538") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "france_numero_d_identification_au_repertoire.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = france_numero_d_identification_au_repertoire_compact("2 55 08 14 168 025 38", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "255081416802538") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "france_numero_d_identification_au_repertoire.h"

void example_many(void) {
    const char *inputs[] = {"2 55 08 14 168 025 38", "§ 55 08 14 168 025 38", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (france_numero_d_identification_au_repertoire_is_valid(inputs[i])) {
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
#include "france_numero_d_identification_au_repertoire.h"

void example_describe(void) {
    france_numero_d_identification_au_repertoire_result result = france_numero_d_identification_au_repertoire_validate("§ 55 08 14 168 025 38");
    assert(result == FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(france_numero_d_identification_au_repertoire_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `2 55 08 14 168 025 38` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK` |
| `185072C12345600` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` |
| `1850775123456` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH` |
| `1850775123456x1` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` |
| `A55081416802538` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE` |
| `055081416802538` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM` |
| `§ 55 08 14 168 025 38` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` |

## Format

15 characters (usually grouped as 1 2 2 2 3 3 2): a 13-character body (sex, birth year and month, department — 2A or 2B for Corsica — commune, and order) followed by a 2-digit Modulus-97 check key.

## Validation rules

Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune, order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo 97, with 2A read as 19 and 2B as 18.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `185072C12345600` |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH` | too few or too many characters once separators are removed | `1850775123456` |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `A55081416802538` |
| `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `055081416802538` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_validate(const char *value)` | Check a value: `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK`, or the kind of the first rule it broke. |
| `bool france_numero_d_identification_au_repertoire_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t france_numero_d_identification_au_repertoire_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `france_numero_d_identification_au_repertoire_validate_n`, `france_numero_d_identification_au_repertoire_is_valid_n`, `france_numero_d_identification_au_repertoire_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `france_numero_d_identification_au_repertoire_result france_numero_d_identification_au_repertoire_parse(const char *value, france_numero_d_identification_au_repertoire_value *out)` | Validate and keep the compact form in a `france_numero_d_identification_au_repertoire_value`. |
| `const char *france_numero_d_identification_au_repertoire_describe(france_numero_d_identification_au_repertoire_result result)` | A short description of the rule, which never contains any part of the input. |
| `france_numero_d_identification_au_repertoire_result` | `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_OK` (0), `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS`, `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_LENGTH`, `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHECKSUM`, `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_DATE`, `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `france_numero_d_identification_au_repertoire_` or `FRANCE_NUMERO_D_IDENTIFICATION_AU_REPERTOIRE_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/france_numero_d_identification_au_repertoire.h`.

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
- **Same as Rust.** Results match the Rust crate `france-numero-d-identification-au-repertoire` for every input.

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

- [Numéro de sécurité sociale en France](https://fr.wikipedia.org/wiki/Num%C3%A9ro_de_s%C3%A9curit%C3%A9_sociale_en_France)
- [Specification](spec/index.md)
- Lily Design System `france-numero-d-identification-au-repertoire-input` and `france-numero-d-identification-au-repertoire-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
