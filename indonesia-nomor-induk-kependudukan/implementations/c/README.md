# indonesia-nomor-induk-kependudukan-with-c

Validate the **Population Identification Number (NIK)** of **Indonesia** — Nomor Induk Kependudukan (NIK) (Indonesia) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`indonesia-nomor-induk-kependudukan`](https://github.com/publicprojects-io/indonesia-nomor-induk-kependudukan/tree/main/implementations/rust): same rules, same results.

## Introduction

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

**Where to find it:** Printed on the Kartu Tanda Penduduk (KTP) national ID card, and required to enrol in BPJS Kesehatan, Indonesia's national government health-insurance body.

| | |
|---|---|
| Country | Indonesia, ISO 3166 code `ID` |
| Identifier | Population Identification Number (NIK) |
| Native name | Nomor Induk Kependudukan (NIK) |
| Check digit | none published; format rules only |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Copy `include/indonesia_nomor_induk_kependudukan.h` and `src/indonesia_nomor_induk_kependudukan.c` into your project, or build the static library:

```sh
make            # build/libindonesia_nomor_induk_kependudukan.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "indonesia_nomor_induk_kependudukan.h"`.

## Quick start

```c
#include "indonesia_nomor_induk_kependudukan.h"

/* A well-formed value passes. */
indonesia_nomor_induk_kependudukan_validate("3171 0145 0180 0001"); /* INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK */
indonesia_nomor_induk_kependudukan_is_valid("3171 0145 0180 0001"); /* true */

/* A malformed value fails with the rule it broke. */
indonesia_nomor_induk_kependudukan_validate("§171 0145 0180 0001"); /* INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "indonesia_nomor_induk_kependudukan.h"

void example_validate(void) {
    const char *typed = "3171 0145 0180 0001";
    if (indonesia_nomor_induk_kependudukan_validate(typed) == INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK) {
        /* Accept the value. */
    }
    assert(indonesia_nomor_induk_kependudukan_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "indonesia_nomor_induk_kependudukan.h"

static const char *message(indonesia_nomor_induk_kependudukan_result result) {
    switch (result) {
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK:
        return "";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH:
        return "This number has the wrong number of characters.";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE:
        return "The date of birth in this number is not a real date.";
    case INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(indonesia_nomor_induk_kependudukan_validate("§171 0145 0180 0001")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "indonesia_nomor_induk_kependudukan.h"

void example_parse(void) {
    indonesia_nomor_induk_kependudukan_value id;
    if (indonesia_nomor_induk_kependudukan_parse("3171 0145 0180 0001", &id) == INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "3171014501800001") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "indonesia_nomor_induk_kependudukan.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = indonesia_nomor_induk_kependudukan_compact("3171 0145 0180 0001", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "3171014501800001") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "indonesia_nomor_induk_kependudukan.h"

void example_many(void) {
    const char *inputs[] = {"3171 0145 0180 0001", "§171 0145 0180 0001", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (indonesia_nomor_induk_kependudukan_is_valid(inputs[i])) {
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
#include "indonesia_nomor_induk_kependudukan.h"

void example_describe(void) {
    indonesia_nomor_induk_kependudukan_result result = indonesia_nomor_induk_kependudukan_validate("§171 0145 0180 0001");
    assert(result == INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(indonesia_nomor_induk_kependudukan_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `3171 0145 0180 0001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171010110800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171015110800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171013110800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` |
| `3171011113800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE` |
| `317101011080000` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH` |
| `0071014501800001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE` |
| `§171 0145 0180 0001` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS` |

## Format

Sixteen digits in the form PPKKCC-DDMMYY-NNNN: the first six digits encode province, regency/city, and sub-district of first registration; the next six encode date of birth (with 40 added to the day-of-month digits for a female holder, e.g. day 10 becomes 50); the final four digits are a sequence number disambiguating same-day-same-subdistrict registrations. No published check digit.

## Validation rules

Sixteen digits: a region code (not 00 for the province), DDMMYY with 40 added to the day for a woman, and a four-digit sequence. No published check digit, so the date is the only other rule.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§171 0145 0180 0001` |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH` | too few or too many characters once separators are removed | `317101011080000` |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `0071014501800001` |
| `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE` | the embedded date of birth is not a real calendar date | `3171011113800001` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_validate(const char *value)` | Check a value: `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK`, or the kind of the first rule it broke. |
| `bool indonesia_nomor_induk_kependudukan_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t indonesia_nomor_induk_kependudukan_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `indonesia_nomor_induk_kependudukan_validate_n`, `indonesia_nomor_induk_kependudukan_is_valid_n`, `indonesia_nomor_induk_kependudukan_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `indonesia_nomor_induk_kependudukan_result indonesia_nomor_induk_kependudukan_parse(const char *value, indonesia_nomor_induk_kependudukan_value *out)` | Validate and keep the compact form in a `indonesia_nomor_induk_kependudukan_value`. |
| `const char *indonesia_nomor_induk_kependudukan_describe(indonesia_nomor_induk_kependudukan_result result)` | A short description of the rule, which never contains any part of the input. |
| `indonesia_nomor_induk_kependudukan_result` | `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_OK` (0), `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS`, `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_LENGTH`, `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHECKSUM`, `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_DATE`, `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `indonesia_nomor_induk_kependudukan_` or `INDONESIA_NOMOR_INDUK_KEPENDUDUKAN_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/indonesia_nomor_induk_kependudukan.h`.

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
- **Same as Rust.** Results match the Rust crate `indonesia-nomor-induk-kependudukan` for every input.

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

- [Nomor Induk Kependudukan](https://en.wikipedia.org/wiki/National_identification_number#Indonesia)
- [Specification](spec/index.md)
- Lily Design System `indonesia-nomor-induk-kependudukan-input` and `indonesia-nomor-induk-kependudukan-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
