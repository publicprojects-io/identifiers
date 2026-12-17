# senegal-carte-d-identite-biometrique-cedeao-with-c

Validate the **ECOWAS Biometric Identity Card Number** of **Senegal** — Numéro de la carte d'identité biométrique CEDEAO (Sénégal) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`senegal-carte-d-identite-biometrique-cedeao`](https://github.com/publicprojects-io/senegal-carte-d-identite-biometrique-cedeao/tree/main/implementations/rust): same rules, same results.

## Introduction

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

**Where to find it:** Printed on the front of the Senegalese ECOWAS biometric identity card, which is also the voter card.

| | |
|---|---|
| Country | Senegal (Sénégal), ISO 3166 code `SN` |
| Identifier | ECOWAS Biometric Identity Card Number |
| Native name | Numéro de la carte d'identité biométrique CEDEAO |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/senegal_carte_d_identite_biometrique_cedeao.h` and `src/senegal_carte_d_identite_biometrique_cedeao.c` into your project, or build the static library:

```sh
make            # build/libsenegal_carte_d_identite_biometrique_cedeao.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "senegal_carte_d_identite_biometrique_cedeao.h"`.

## Quick start

```c
#include "senegal_carte_d_identite_biometrique_cedeao.h"

/* A well-formed value passes. */
senegal_carte_d_identite_biometrique_cedeao_validate("1 01 19800115 12345 6"); /* SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK */
senegal_carte_d_identite_biometrique_cedeao_is_valid("1 01 19800115 12345 6"); /* true */

/* A malformed value fails with the rule it broke. */
senegal_carte_d_identite_biometrique_cedeao_validate("§ 01 19800115 12345 6"); /* SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "senegal_carte_d_identite_biometrique_cedeao.h"

void example_validate(void) {
    const char *typed = "1 01 19800115 12345 6";
    if (senegal_carte_d_identite_biometrique_cedeao_validate(typed) == SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK) {
        /* Accept the value. */
    }
    assert(senegal_carte_d_identite_biometrique_cedeao_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "senegal_carte_d_identite_biometrique_cedeao.h"

static const char *message(senegal_carte_d_identite_biometrique_cedeao_result result) {
    switch (result) {
    case SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK:
        return "";
    case SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH:
        return "This number has the wrong number of characters.";
    case SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE:
        return "The date of birth in this number is not a real date.";
    case SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(senegal_carte_d_identite_biometrique_cedeao_validate("§ 01 19800115 12345 6")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "senegal_carte_d_identite_biometrique_cedeao.h"

void example_parse(void) {
    senegal_carte_d_identite_biometrique_cedeao_value id;
    if (senegal_carte_d_identite_biometrique_cedeao_parse("1 01 19800115 12345 6", &id) == SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "10119800115123456") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "senegal_carte_d_identite_biometrique_cedeao.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = senegal_carte_d_identite_biometrique_cedeao_compact("1 01 19800115 12345 6", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "10119800115123456") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "senegal_carte_d_identite_biometrique_cedeao.h"

void example_many(void) {
    const char *inputs[] = {"1 01 19800115 12345 6", "§ 01 19800115 12345 6", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (senegal_carte_d_identite_biometrique_cedeao_is_valid(inputs[i])) {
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
#include "senegal_carte_d_identite_biometrique_cedeao.h"

void example_describe(void) {
    senegal_carte_d_identite_biometrique_cedeao_result result = senegal_carte_d_identite_biometrique_cedeao_validate("§ 01 19800115 12345 6");
    assert(result == SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(senegal_carte_d_identite_biometrique_cedeao_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `1 01 19800115 12345 6` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` |
| `1011980011512345` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH` |
| `30119800115123456` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE` |
| `10119800230123456` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE` |
| `21420000229000011` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` |
| `§ 01 19800115 12345 6` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS` |

## Format

Seventeen digits under Decree 2016-1536: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

## Validation rules

Seventeen digits (Decree 2016-1536), the ECOWAS identity card number: a sex digit (1 male, 2 female), a two-digit region code, the date of birth as YYYYMMDD, five serial digits and a check digit whose algorithm is not published.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§ 01 19800115 12345 6` |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH` | too few or too many characters once separators are removed | `1011980011512345` |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `30119800115123456` |
| `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE` | the embedded date of birth is not a real calendar date | `10119800230123456` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `senegal_carte_d_identite_biometrique_cedeao_result senegal_carte_d_identite_biometrique_cedeao_validate(const char *value)` | Check a value: `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK`, or the kind of the first rule it broke. |
| `bool senegal_carte_d_identite_biometrique_cedeao_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t senegal_carte_d_identite_biometrique_cedeao_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `senegal_carte_d_identite_biometrique_cedeao_validate_n`, `senegal_carte_d_identite_biometrique_cedeao_is_valid_n`, `senegal_carte_d_identite_biometrique_cedeao_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `senegal_carte_d_identite_biometrique_cedeao_result senegal_carte_d_identite_biometrique_cedeao_parse(const char *value, senegal_carte_d_identite_biometrique_cedeao_value *out)` | Validate and keep the compact form in a `senegal_carte_d_identite_biometrique_cedeao_value`. |
| `const char *senegal_carte_d_identite_biometrique_cedeao_describe(senegal_carte_d_identite_biometrique_cedeao_result result)` | A short description of the rule, which never contains any part of the input. |
| `senegal_carte_d_identite_biometrique_cedeao_result` | `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_OK` (0), `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS`, `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_LENGTH`, `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHECKSUM`, `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_DATE`, `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `senegal_carte_d_identite_biometrique_cedeao_` or `SENEGAL_CARTE_D_IDENTITE_BIOMETRIQUE_CEDEAO_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/senegal_carte_d_identite_biometrique_cedeao.h`.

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
- **Same as Rust.** Results match the Rust crate `senegal-carte-d-identite-biometrique-cedeao` for every input.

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
- Lily Design System `senegal-carte-d-identite-biometrique-cedeao-input` and `senegal-carte-d-identite-biometrique-cedeao-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
