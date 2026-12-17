# peru-documento-nacional-de-identidad-with-cpp

Validate the **National Identity Document (DNI)** of **Peru** — Documento Nacional de Identidad (DNI) (Perú) — in C++.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C++ twin of the Rust crate [`peru-documento-nacional-de-identidad`](https://github.com/publicprojects-io/peru-documento-nacional-de-identidad/tree/main/implementations/rust): same rules, same results.

## Introduction

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

**Where to find it:** Printed on the front of the DNI card issued by RENIEC, and asked for in almost every dealing with the state, a bank or a health service.

| | |
|---|---|
| Country | Peru (Perú), ISO 3166 code `PE` |
| Identifier | National Identity Document (DNI) |
| Native name | Documento Nacional de Identidad (DNI) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

The library is a single header, `include/publicprojects/peru_documento_nacional_de_identidad.hpp`: copy it into your
project, or let CMake fetch it and link the target `publicprojects::peru_documento_nacional_de_identidad`:

```cmake
include(FetchContent)
FetchContent_Declare(peru_documento_nacional_de_identidad
  GIT_REPOSITORY https://github.com/publicprojects-io/peru-documento-nacional-de-identidad.git
  GIT_TAG implementations/cpp/v0.1.0
  SOURCE_SUBDIR implementations/cpp)
FetchContent_MakeAvailable(peru_documento_nacional_de_identidad)
target_link_libraries(your_target PRIVATE publicprojects::peru_documento_nacional_de_identidad)
```

After `cmake --install`, `find_package(peru_documento_nacional_de_identidad CONFIG REQUIRED)` provides the same target.

The library needs C++17 or later and only the standard library. Include it as `#include <publicprojects/peru_documento_nacional_de_identidad.hpp>`; everything is in the namespace `publicprojects::peru_documento_nacional_de_identidad`, so it can be used alongside the other identifier libraries of this family.

## Quick start

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

// A well-formed value passes.
id::validate("10117410-2"); // std::nullopt
id::is_valid("10117410-2"); // true

// A malformed value fails with the rule it broke.
id::validate("§0117410-2"); // id::error_kind::characters
```

## Tutorial

### 1. Validate what the user typed

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

int main() {
    const std::string typed = "10117410-2";
    if (const auto error = id::validate(typed); !error) {
        // No rule is broken: accept the value.
    }
    assert(id::is_valid(typed));
}
```

### 2. Tell the user what is wrong

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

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

    const auto error = id::validate("§0117410-2");
    assert(error && message(*error) == "This number contains characters that are not allowed.");
}
```

### 3. Keep the validated value

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

int main() {
    const id::identifier parsed = id::identifier::parse("10117410-2");
    assert(parsed.value() == "101174102");
    assert(parsed.value().size() == 9);
}
```

### 4. Normalize before storing

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

int main() {
    assert(id::compact("10117410-2") == "101174102");
}
```

### 5. Check many values at once

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

int main() {
    const std::vector<std::string> inputs = {"10117410-2", "§0117410-2", ""};
    std::vector<std::string> accepted;
    int problems = 0;
    for (const std::string& value : inputs) {
        if (id::is_valid(value)) {
            accepted.push_back(value);
        } else {
            ++problems;
        }
    }
    assert(accepted.size() == 1 && accepted[0] == "10117410-2");
    assert(problems == 2);
}
```

### 6. Catch an invalid value

```cpp
#include <publicprojects/peru_documento_nacional_de_identidad.hpp>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace id = publicprojects::peru_documento_nacional_de_identidad;

int main() {
    try {
        static_cast<void>(id::identifier::parse("§0117410-2"));
        assert(false && "parse accepted an invalid value");
    } catch (const id::identifier_error& e) {
        assert(e.kind() == id::error_kind::characters);
        assert(std::string_view(e.what()) == "characters that cannot appear in this identifier");
    }
    assert(!id::identifier::try_parse("§0117410-2"));
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `10117410-2` | `std::nullopt` |
| `10117410` | `std::nullopt` |
| `10117410-G` | `std::nullopt` |
| `10117410-3` | `error_kind::checksum` |
| `1011741020` | `error_kind::length` |
| `§0117410-2` | `error_kind::characters` |

## Format

Eight digits, the Código Único de Identificación (CUI), often followed by a hyphen and a check character (10117410-2). The check character is a digit or a letter: multiply the eight digits by the weights 3, 2, 7, 6, 5, 4, 3, 2, sum them and take the remainder modulo 11, r; the digit is "65432110987"[r] and the letter "KJIHGFEDCBA"[r], and either is accepted.

## Validation rules

Eight digits, optionally followed by a check character. With weights 3 2 7 6 5 4 3 2 and r the sum modulo 11, the check is the digit at position r of `65432110987` or the letter at position r of `KJIHGFEDCBA`; either is accepted.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `error_kind::characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `§0117410-2` |
| `error_kind::length` | too few or too many characters once separators are removed | `1011741020` |
| `error_kind::checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `10117410-3` |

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
- **Same as Rust.** Results match the Rust crate `peru-documento-nacional-de-identidad` for every input.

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

- [Documento Nacional de Identidad (Perú)](https://es.wikipedia.org/wiki/Documento_Nacional_de_Identidad_(Per%C3%BA))
- [Specification](spec/index.md)
- Lily Design System `peru-documento-nacional-de-identidad-input` and `peru-documento-nacional-de-identidad-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
