# portugal-numero-de-identificacao-fiscal-with-c

Validate the **Tax Identification Number (NIF)** of **Portugal** — Número de Identificação Fiscal (NIF) (Portugal) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`portugal-numero-de-identificacao-fiscal`](https://github.com/publicprojects-io/portugal-numero-de-identificacao-fiscal/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, the first eight sequential and the ninth a check digit. The leading digit encodes the entity type: 1–3 individuals; 45 non-residents earning Portuguese income subject to withholding; 5 resident legal entities; 6 public administration; 70/74/75 indivisible estates; 71 non-resident entities subject to definitive withholding; 72 investment funds; 77 NIFs allocated by the tax authority; 78 non-residents in the VAT refund scheme; 79 special cases; 8 sole traders (legacy); 90/91 condominiums, irregular societies, undivided inheritances; 98 non-residents without permanent establishment; 99 civil societies without legal personality.

**Where to find it:** Portuguese Cartão de Cidadão (which carries the NIF alongside the civil identification number), tax invoices, employer/contract documents, and the Portal das Finanças.

| | |
|---|---|
| Country | Portugal, ISO 3166 code `PT` |
| Identifier | Tax Identification Number (NIF) |
| Native name | Número de Identificação Fiscal (NIF) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/portugal_numero_de_identificacao_fiscal.h` and `src/portugal_numero_de_identificacao_fiscal.c` into your project, or build the static library:

```sh
make            # build/libportugal_numero_de_identificacao_fiscal.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "portugal_numero_de_identificacao_fiscal.h"`.

## Quick start

```c
#include "portugal_numero_de_identificacao_fiscal.h"

/* A well-formed value passes. */
portugal_numero_de_identificacao_fiscal_validate("123456789"); /* PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK */
portugal_numero_de_identificacao_fiscal_is_valid("123456789"); /* true */

/* A malformed value fails with the rule it broke. */
portugal_numero_de_identificacao_fiscal_validate("§23456789"); /* PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "portugal_numero_de_identificacao_fiscal.h"

void example_validate(void) {
    const char *typed = "123456789";
    if (portugal_numero_de_identificacao_fiscal_validate(typed) == PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK) {
        /* Accept the value. */
    }
    assert(portugal_numero_de_identificacao_fiscal_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "portugal_numero_de_identificacao_fiscal.h"

static const char *message(portugal_numero_de_identificacao_fiscal_result result) {
    switch (result) {
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK:
        return "";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH:
        return "This number has the wrong number of characters.";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_DATE:
        return "The date of birth in this number is not a real date.";
    case PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(portugal_numero_de_identificacao_fiscal_validate("§23456789")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "portugal_numero_de_identificacao_fiscal.h"

void example_parse(void) {
    portugal_numero_de_identificacao_fiscal_value id;
    if (portugal_numero_de_identificacao_fiscal_parse("123456789", &id) == PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "123456789") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "portugal_numero_de_identificacao_fiscal.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = portugal_numero_de_identificacao_fiscal_compact("123456789", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "123456789") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "portugal_numero_de_identificacao_fiscal.h"

void example_many(void) {
    const char *inputs[] = {"123456789", "§23456789", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (portugal_numero_de_identificacao_fiscal_is_valid(inputs[i])) {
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
#include "portugal_numero_de_identificacao_fiscal.h"

void example_describe(void) {
    portugal_numero_de_identificacao_fiscal_result result = portugal_numero_de_identificacao_fiscal_validate("§23456789");
    assert(result == PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(portugal_numero_de_identificacao_fiscal_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123456789` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` |
| `123456788` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM` |
| `12345678` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH` |
| `12345678x` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` |
| `200000080` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` |
| `200000020` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` |
| `123456780` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM` |
| `§23456789` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` |

## Format

9 digits; the leading digit(s) encode the kind of taxpayer (1-3 personal, 45 non-resident citizen, 5 legal person, etc.).

## Validation rules

Nine digits, the ninth 11 minus the first eight (weights 9 to 2) modulo 11, or 0 when that is 10 or 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `12345678x` |
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH` | too few or too many characters once separators are removed | `12345678` |
| `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123456788` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_validate(const char *value)` | Check a value: `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK`, or the kind of the first rule it broke. |
| `bool portugal_numero_de_identificacao_fiscal_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t portugal_numero_de_identificacao_fiscal_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `portugal_numero_de_identificacao_fiscal_validate_n`, `portugal_numero_de_identificacao_fiscal_is_valid_n`, `portugal_numero_de_identificacao_fiscal_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `portugal_numero_de_identificacao_fiscal_result portugal_numero_de_identificacao_fiscal_parse(const char *value, portugal_numero_de_identificacao_fiscal_value *out)` | Validate and keep the compact form in a `portugal_numero_de_identificacao_fiscal_value`. |
| `const char *portugal_numero_de_identificacao_fiscal_describe(portugal_numero_de_identificacao_fiscal_result result)` | A short description of the rule, which never contains any part of the input. |
| `portugal_numero_de_identificacao_fiscal_result` | `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_OK` (0), `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS`, `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_LENGTH`, `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHECKSUM`, `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_DATE`, `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `portugal_numero_de_identificacao_fiscal_` or `PORTUGAL_NUMERO_DE_IDENTIFICACAO_FISCAL_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/portugal_numero_de_identificacao_fiscal.h`.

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
- **Same as Rust.** Results match the Rust crate `portugal-numero-de-identificacao-fiscal` for every input.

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

- [Personal identification number (Portugal)](https://en.wikipedia.org/wiki/Personal_identification_number_(Portugal))
- [Specification](spec/index.md)
- Lily Design System `portugal-numero-de-identificacao-fiscal-input` and `portugal-numero-de-identificacao-fiscal-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
