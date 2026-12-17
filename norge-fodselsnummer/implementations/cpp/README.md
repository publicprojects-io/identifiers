# norge-fodselsnummer-with-cpp

Validate the **Birth Number / 11-digit Personal ID** of **Norway** — Fødselsnummer (Norge) — in C++.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C++ twin of the Rust crate [`norge-fodselsnummer`](https://github.com/publicprojects-io/norge-fodselsnummer/tree/main/implementations/rust): same rules, same results.

## Introduction

Eleven digits where the first six are the date of birth (DDMMYY) and the next three are a personal/serial number — odd for males, even for females. The final two digits are check digits computed using a weighted Modulus-11.

**Where to find it:** Norwegian passport, national ID card, driving licence, bank cards, payslips, and the Altinn government portal.

| | |
|---|---|
| Country | Norway (Norge), ISO 3166 code `NO` |
| Identifier | Birth Number / 11-digit Personal ID |
| Native name | Fødselsnummer |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

The library is a single header, `include/publicprojects/norge_fodselsnummer.hpp`: copy it into your
project, or let CMake fetch it and link the target `publicprojects::norge_fodselsnummer`:

```cmake
include(FetchContent)
FetchContent_Declare(norge_fodselsnummer
  GIT_REPOSITORY https://github.com/publicprojects-io/norge-fodselsnummer.git
  GIT_TAG implementations/cpp/v0.1.0
  SOURCE_SUBDIR implementations/cpp)
FetchContent_MakeAvailable(norge_fodselsnummer)
target_link_libraries(your_target PRIVATE publicprojects::norge_fodselsnummer)
```

After `cmake --install`, `find_package(norge_fodselsnummer CONFIG REQUIRED)` provides the same target.

The library needs C++17 or later and only the standard library. Include it as `#include <publicprojects/norge_fodselsnummer.hpp>`; everything is in the namespace `publicprojects::norge_fodselsnummer`, so it can be used alongside the other identifier libraries of this family.

## Quick start

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

namespace id = publicprojects::norge_fodselsnummer;

// A well-formed value passes.
id::validate("01010750160"); // std::nullopt
id::is_valid("01010750160"); // true

// A malformed value fails with the rule it broke.
id::validate("§1010750160"); // id::error_kind::characters
```

## Tutorial

### 1. Validate what the user typed

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::norge_fodselsnummer;

int main() {
    const std::string typed = "01010750160";
    if (const auto error = id::validate(typed); !error) {
        // No rule is broken: accept the value.
    }
    assert(id::is_valid(typed));
}
```

### 2. Tell the user what is wrong

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::norge_fodselsnummer;

int main() {
    const auto message = [](id::error_kind error) -> std::string_view {
        switch (error) {
        case id::error_kind::characters:
            return "This number contains characters that are not allowed.";
        case id::error_kind::length:
            return "This number has the wrong number of characters.";
        case id::error_kind::checksum:
            return "This number looks mistyped: its check digit does not match.";
        case id::error_kind::date:
            return "The date of birth in this number is not a real date.";
        case id::error_kind::structure:
            return "This number does not follow the issuing rules.";
        }
        return "This number is not valid.";
    };

    const auto error = id::validate("§1010750160");
    assert(error && message(*error) == "This number contains characters that are not allowed.");
}
```

### 3. Keep the validated value

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::norge_fodselsnummer;

int main() {
    const id::identifier parsed = id::identifier::parse("01010750160");
    assert(parsed.value() == "01010750160");
    assert(parsed.value().size() == 11);
}
```

### 4. Normalize before storing

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::norge_fodselsnummer;

int main() {
    assert(id::compact("01010750160") == "01010750160");
}
```

### 5. Check many values at once

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::norge_fodselsnummer;

int main() {
    const std::vector<std::string> inputs = {"01010750160", "§1010750160", ""};
    std::vector<std::string> accepted;
    int problems = 0;
    for (const std::string& value : inputs) {
        if (id::is_valid(value)) {
            accepted.push_back(value);
        } else {
            ++problems;
        }
    }
    assert(accepted.size() == 1 && accepted[0] == "01010750160");
    assert(problems == 2);
}
```

### 6. Catch an invalid value

```cpp
#include <publicprojects/norge_fodselsnummer.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::norge_fodselsnummer;

int main() {
    try {
        static_cast<void>(id::identifier::parse("§1010750160"));
        assert(false && "parse accepted an invalid value");
    } catch (const id::identifier_error& e) {
        assert(e.kind() == id::error_kind::characters);
        assert(std::string_view(e.what()) == "characters that cannot appear in this identifier");
    }
    assert(!id::identifier::try_parse("§1010750160"));
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `01010750160` | `std::nullopt` |
| `0101851000` | `error_kind::length` |
| `0101851000x` | `error_kind::characters` |
| `81010750160` | `error_kind::date` |
| `11010750160` | `error_kind::checksum` |
| `§1010750160` | `error_kind::characters` |

## Format

11 digits where the first 6 represent the date of birth (DDMMYY).

## Validation rules

Eleven digits: DDMMYY, a three-digit individual number and two Modulus-11 check digits (weights 3 7 6 1 8 9 4 5 2, then 5 4 3 2 7 6 5 4 3 2 over the ten digits so far); a check that would be 10 is never issued. A D-number adds 4 to the first digit of the day, an H-number adds 4 to the first digit of the month. The century comes from the individual number and the year.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `error_kind::characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `0101851000x` |
| `error_kind::length` | too few or too many characters once separators are removed | `0101851000` |
| `error_kind::date` | the embedded date of birth is not a real calendar date | `81010750160` |
| `error_kind::checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `11010750160` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(std::string_view) -> std::optional<error_kind>` | Check a value; on failure, name the rule it broke. |
| `is_valid(std::string_view) -> bool` | Check a value when only yes or no matters. |
| `compact(std::string_view) -> std::string` | The normalized form that is validated and stored. |
| `identifier` | A validated value: `parse` (throws), `try_parse` (returns `std::optional`), `value`, `==`, `!=`, `<`, `<=`, `>`, `>=`, `std::hash`. |
| `error_kind` | `characters`, `length`, `checksum`, `date`, `structure`; `describe(error_kind)` gives a fixed description. |
| `identifier_error` | Thrown by `identifier::parse`; derives from `std::invalid_argument`; `kind()` names the rule broken. |

Every function is total over strings: only `identifier::parse` throws, and only `identifier_error` (or `std::bad_alloc`). The input is read as bytes, as Rust reads a `&str`; UTF-8 is expected but never required. Full documentation is in the header's Doxygen comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Header-only.** One header, no dependencies beyond the C++17 standard library, no macros, no global state; private helpers live in the namespace `detail`.
- **Strict.** Built and tested with `-Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow`, and again under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests that never consult the locale, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `norge-fodselsnummer` for every input.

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
make test   # strict warnings, then AddressSanitizer and UBSan; unit tests, worked examples and the README examples
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

## References

- [National identification number — Norway](https://en.wikipedia.org/wiki/National_identification_number#Norway)
- [Specification](spec/index.md)
- Lily Design System `norge-fodselsnummer-input` and `norge-fodselsnummer-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
