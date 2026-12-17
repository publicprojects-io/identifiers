# hong-kong-identity-card-with-cpp

Validate the **Hong Kong Identity Card Number** of **Hong Kong** — 香港身份證號碼 (香港 (Hēunggóng)) — in C++.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C++ twin of the Rust crate [`hong-kong-identity-card`](https://github.com/publicprojects-io/hong-kong-identity-card/tree/main/implementations/rust): same rules, same results.

## Introduction

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

**Where to find it:** Printed on the Hong Kong Identity Card, and asked for by hospitals, clinics, banks, employers and government services.

| | |
|---|---|
| Country | Hong Kong (香港 (Hēunggóng)), ISO 3166 code `HK` |
| Identifier | Hong Kong Identity Card Number |
| Native name | 香港身份證號碼 |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

The library is a single header, `include/publicprojects/hong_kong_identity_card.hpp`: copy it into your
project, or let CMake fetch it and link the target `publicprojects::hong_kong_identity_card`:

```cmake
include(FetchContent)
FetchContent_Declare(hong_kong_identity_card
  GIT_REPOSITORY https://github.com/publicprojects-io/hong-kong-identity-card.git
  GIT_TAG implementations/cpp/v0.1.0
  SOURCE_SUBDIR implementations/cpp)
FetchContent_MakeAvailable(hong_kong_identity_card)
target_link_libraries(your_target PRIVATE publicprojects::hong_kong_identity_card)
```

After `cmake --install`, `find_package(hong_kong_identity_card CONFIG REQUIRED)` provides the same target.

The library needs C++17 or later and only the standard library. Include it as `#include <publicprojects/hong_kong_identity_card.hpp>`; everything is in the namespace `publicprojects::hong_kong_identity_card`, so it can be used alongside the other identifier libraries of this family.

## Quick start

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

namespace id = publicprojects::hong_kong_identity_card;

// A well-formed value passes.
id::validate("A123456(3)"); // std::nullopt
id::is_valid("A123456(3)"); // true

// A malformed value fails with the rule it broke.
id::validate("§123456(3)"); // id::error_kind::characters
```

## Tutorial

### 1. Validate what the user typed

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::hong_kong_identity_card;

int main() {
    const std::string typed = "A123456(3)";
    if (const auto error = id::validate(typed); !error) {
        // No rule is broken: accept the value.
    }
    assert(id::is_valid(typed));
}
```

### 2. Tell the user what is wrong

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::hong_kong_identity_card;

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

    const auto error = id::validate("§123456(3)");
    assert(error && message(*error) == "This number contains characters that are not allowed.");
}
```

### 3. Keep the validated value

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::hong_kong_identity_card;

int main() {
    const id::identifier parsed = id::identifier::parse("A123456(3)");
    assert(parsed.value() == "A1234563");
    assert(parsed.value().size() == 8);
}
```

### 4. Normalize before storing

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::hong_kong_identity_card;

int main() {
    assert(id::compact("A123456(3)") == "A1234563");
}
```

### 5. Check many values at once

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::hong_kong_identity_card;

int main() {
    const std::vector<std::string> inputs = {"A123456(3)", "§123456(3)", ""};
    std::vector<std::string> accepted;
    int problems = 0;
    for (const std::string& value : inputs) {
        if (id::is_valid(value)) {
            accepted.push_back(value);
        } else {
            ++problems;
        }
    }
    assert(accepted.size() == 1 && accepted[0] == "A123456(3)");
    assert(problems == 2);
}
```

### 6. Catch an invalid value

```cpp
#include <publicprojects/hong_kong_identity_card.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::hong_kong_identity_card;

int main() {
    try {
        static_cast<void>(id::identifier::parse("§123456(3)"));
        assert(false && "parse accepted an invalid value");
    } catch (const id::identifier_error& e) {
        assert(e.kind() == id::error_kind::characters);
        assert(std::string_view(e.what()) == "characters that cannot appear in this identifier");
    }
    assert(!id::identifier::try_parse("§123456(3)"));
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `A123456(3)` | `std::nullopt` |
| `A1234563` | `std::nullopt` |
| `A123456(4)` | `error_kind::checksum` |
| `123456AB(3)` | `error_kind::structure` |
| `A12345(3)` | `error_kind::length` |
| `a123456(3)` | `error_kind::characters` |
| `AB123402(A)` | `std::nullopt` |
| `A123404(0)` | `std::nullopt` |
| `ABC12345(6)` | `error_kind::structure` |
| `A123456(B)` | `error_kind::structure` |
| `§123456(3)` | `error_kind::characters` |

## Format

One or two letters, six digits and a check digit in parentheses, such as A123456(3). The check digit is 0 to 9 or A. Each letter counts as A=10 to Z=35, and a single letter is preceded by a space counted as 36; the eight values are multiplied by 9,8,7,6,5,4,3,2 and summed, and the check digit is 11 minus the sum's Modulus-11 remainder (0 when the remainder is 0, and A when the result is 10).

## Validation rules

One or two letters, six digits and a check digit or A. Each letter is 10 (A) to 35 (Z), a single letter is preceded by a 36, and the weights run 9 down to 2; the check is 11 minus the sum modulo 11 (10 is A, 11 is 0).

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `error_kind::characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `a123456(3)` |
| `error_kind::structure` | a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued | `123456AB(3)` |
| `error_kind::length` | too few or too many characters once separators are removed | `A12345(3)` |
| `error_kind::checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `A123456(4)` |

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
- **Same as Rust.** Results match the Rust crate `hong-kong-identity-card` for every input.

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

- [Hong Kong identity card](https://en.wikipedia.org/wiki/Hong_Kong_identity_card)
- [Specification](spec/index.md)
- Lily Design System `hong-kong-identity-card-input` and `hong-kong-identity-card-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
