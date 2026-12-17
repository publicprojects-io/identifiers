# kyrgyzstan-zheke-identifikatsiyalyk-nomer-with-c

Validate the **Personal Identification Number (PIN)** of **Kyrgyzstan** — Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) (Кыргызстан (Kyrgyzstan)) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`kyrgyzstan-zheke-identifikatsiyalyk-nomer`](https://github.com/publicprojects-io/kyrgyzstan-zheke-identifikatsiyalyk-nomer/tree/main/implementations/rust): same rules, same results.

## Introduction

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

**Where to find it:** Printed on the Kyrgyz identity card and passport, and on birth certificates; used as the tax number on tax and social-insurance documents.

| | |
|---|---|
| Country | Kyrgyzstan (Кыргызстан (Kyrgyzstan)), ISO 3166 code `KG` |
| Identifier | Personal Identification Number (PIN) |
| Native name | Жеке идентификациялык номер / Персональный идентификационный номер (ПИН) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/kyrgyzstan_zheke_identifikatsiyalyk_nomer.h` and `src/kyrgyzstan_zheke_identifikatsiyalyk_nomer.c` into your project, or build the static library:

```sh
make            # build/libkyrgyzstan_zheke_identifikatsiyalyk_nomer.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"`.

## Quick start

```c
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

/* A well-formed value passes. */
kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate("21501199010012"); /* KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK */
kyrgyzstan_zheke_identifikatsiyalyk_nomer_is_valid("21501199010012"); /* true */

/* A malformed value fails with the rule it broke. */
kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate("§1501199010012"); /* KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

void example_validate(void) {
    const char *typed = "21501199010012";
    if (kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate(typed) == KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK) {
        /* Accept the value. */
    }
    assert(kyrgyzstan_zheke_identifikatsiyalyk_nomer_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

static const char *message(kyrgyzstan_zheke_identifikatsiyalyk_nomer_result result) {
    switch (result) {
    case KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK:
        return "";
    case KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH:
        return "This number has the wrong number of characters.";
    case KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE:
        return "The date of birth in this number is not a real date.";
    case KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate("§1501199010012")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

void example_parse(void) {
    kyrgyzstan_zheke_identifikatsiyalyk_nomer_value id;
    if (kyrgyzstan_zheke_identifikatsiyalyk_nomer_parse("21501199010012", &id) == KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "21501199010012") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = kyrgyzstan_zheke_identifikatsiyalyk_nomer_compact("21501199010012", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "21501199010012") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

void example_many(void) {
    const char *inputs[] = {"21501199010012", "§1501199010012", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (kyrgyzstan_zheke_identifikatsiyalyk_nomer_is_valid(inputs[i])) {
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
#include "kyrgyzstan_zheke_identifikatsiyalyk_nomer.h"

void example_describe(void) {
    kyrgyzstan_zheke_identifikatsiyalyk_nomer_result result = kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate("§1501199010012");
    assert(result == KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(kyrgyzstan_zheke_identifikatsiyalyk_nomer_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `21501199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` |
| `2150119901001` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH` |
| `01501199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE` |
| `23002199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE` |
| `12902200050011` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` |
| `§1501199010012` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS` |

## Format

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN).

## Validation rules

Fourteen digits: a sex digit (1 female, 2 male), the date of birth as DDMMYYYY, a registration sign, a three-digit serial and a check digit whose algorithm is not published. The same number is the individual's tax number (INN); a legal entity's begins with 0.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§1501199010012` |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH` | too few or too many characters once separators are removed | `2150119901001` |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `01501199010012` |
| `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE` | the embedded date of birth is not a real calendar date | `23002199010012` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `kyrgyzstan_zheke_identifikatsiyalyk_nomer_result kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate(const char *value)` | Check a value: `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK`, or the kind of the first rule it broke. |
| `bool kyrgyzstan_zheke_identifikatsiyalyk_nomer_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t kyrgyzstan_zheke_identifikatsiyalyk_nomer_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `kyrgyzstan_zheke_identifikatsiyalyk_nomer_validate_n`, `kyrgyzstan_zheke_identifikatsiyalyk_nomer_is_valid_n`, `kyrgyzstan_zheke_identifikatsiyalyk_nomer_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `kyrgyzstan_zheke_identifikatsiyalyk_nomer_result kyrgyzstan_zheke_identifikatsiyalyk_nomer_parse(const char *value, kyrgyzstan_zheke_identifikatsiyalyk_nomer_value *out)` | Validate and keep the compact form in a `kyrgyzstan_zheke_identifikatsiyalyk_nomer_value`. |
| `const char *kyrgyzstan_zheke_identifikatsiyalyk_nomer_describe(kyrgyzstan_zheke_identifikatsiyalyk_nomer_result result)` | A short description of the rule, which never contains any part of the input. |
| `kyrgyzstan_zheke_identifikatsiyalyk_nomer_result` | `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_OK` (0), `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS`, `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_LENGTH`, `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHECKSUM`, `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_DATE`, `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `kyrgyzstan_zheke_identifikatsiyalyk_nomer_` or `KYRGYZSTAN_ZHEKE_IDENTIFIKATSIYALYK_NOMER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/kyrgyzstan_zheke_identifikatsiyalyk_nomer.h`.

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
- **Same as Rust.** Results match the Rust crate `kyrgyzstan-zheke-identifikatsiyalyk-nomer` for every input.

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
- Lily Design System `kyrgyzstan-zheke-identifikatsiyalyk-nomer-input` and `kyrgyzstan-zheke-identifikatsiyalyk-nomer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
