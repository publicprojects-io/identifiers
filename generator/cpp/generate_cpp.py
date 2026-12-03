#!/usr/bin/env python3
"""Generate one self-contained, header-only C++17 library per national identifier.

Each library is the C++ twin of the Rust crate of the same identifier: the same rules, the same
error kinds, the same worked examples. Names, documentation and examples come from the Rust
definitions through generate.py (see lang_common.py); only the validator code and any extra tests
come from generator/cpp/defs/*.cpp (see FORMAT.md). Libraries share no code.

Usage: python3 -I generator/cpp/generate_cpp.py [slug-or-def-name ...]
Output: <crate>/<crate>-cpp/
"""

import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import lang_common as lc  # noqa: E402
from lang_common import rs  # noqa: E402

CXX_STANDARD = "17"
CMAKE_MINIMUM = "3.16"
WARNINGS = "-Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow"
ALIAS = "id"  # the namespace alias the README examples use


def code_str(v, suffix="sv"):
    """A C++ string literal for test code: ASCII printable kept, every other byte of the UTF-8
    encoding written as a three-digit octal escape (which cannot run into a following digit)."""
    out = []
    for b in v.encode("utf-8"):
        ch = chr(b)
        if ch in '"\\':
            out.append("\\" + ch)
        elif 32 <= b < 127 and ch != "?":  # "?" is escaped to rule out trigraphs
            out.append(ch)
        else:
            out.append(f"\\{b:03o}")
    return '"' + "".join(out) + '"' + suffix


def s(v):
    """A C++ string literal for documentation: readable, non-ASCII kept as UTF-8."""
    out = []
    for ch in v:
        if ch in '"\\':
            out.append("\\" + ch)
        elif ord(ch) < 32 or ord(ch) == 127:
            out.append(f"\\{ord(ch):03o}")
        else:
            out.append(ch)
    return '"' + "".join(out) + '"'


def indent(text, n=4):
    pad = " " * n
    return "\n".join(pad + line if line.strip() else "" for line in text.split("\n"))


def doc(text, prefix="/// "):
    return lc.wrap(text, prefix)


def bullet(text):
    """A Doxygen list item, wrapped, with continuation lines indented under the text."""
    return "///  - " + lc.wrap(text, "///    ")[len("///    "):]


def kind_id(k):
    return f"error_kind::{k.lower()}"


def include_path(c):
    return f"publicprojects/{c.lib}.hpp"


def tutorial(c, lit=s):
    """(title, body) pairs; each body uses the namespace alias `id` and <cassert>. `lit` writes
    the string literals (readable for the README, escaped for the test program)."""
    a = ALIAS
    ex, bad, cex = lit(c.example), lit(c.bad), lit(c.compact_example)
    msgs = "\n".join(f"    case {a}::{kind_id(k)}:\n        return {s(rs.USER_MESSAGES[k])};" for k in lc.KINDS)
    return [
        ("1. Validate what the user typed", f"""const std::string typed = {ex};
if (const auto error = {a}::validate(typed); !error) {{
    // No rule is broken: accept the value.
}}
assert({a}::is_valid(typed));"""),
        ("2. Tell the user what is wrong", f"""const auto message = []({a}::error_kind error) -> std::string_view {{
    switch (error) {{
{msgs}
    }}
    return "This number is not valid.";
}};

const auto error = {a}::validate({bad});
assert(error && message(*error) == {s(rs.USER_MESSAGES["Characters"])});"""),
        ("3. Keep the validated value", f"""const {a}::identifier parsed = {a}::identifier::parse({ex});
assert(parsed.value() == {cex});
assert(parsed.value().size() == {len(c.compact_example.encode("utf-8"))});"""),
        ("4. Normalize before storing", f"""assert({a}::compact({ex}) == {cex});"""),
        ("5. Check many values at once", f"""const std::vector<std::string> inputs = {{{ex}, {bad}, ""}};
std::vector<std::string> accepted;
int problems = 0;
for (const std::string& value : inputs) {{
    if ({a}::is_valid(value)) {{
        accepted.push_back(value);
    }} else {{
        ++problems;
    }}
}}
assert(accepted.size() == 1 && accepted[0] == {ex});
assert(problems == 2);"""),
        ("6. Catch an invalid value", f"""try {{
    static_cast<void>({a}::identifier::parse({bad}));
    assert(false && "parse accepted an invalid value");
}} catch (const {a}::identifier_error& e) {{
    assert(e.kind() == {a}::{kind_id("Characters")});
    assert(std::string_view(e.what()) == {s(lc.MESSAGES["Characters"])});
}}
assert(!{a}::identifier::try_parse({bad}));"""),
    ]


def readme_snippet(c, body):
    return f"""#include <{include_path(c)}>

#include <cassert>
#include <string>
#include <string_view>
#include <vector>

namespace {ALIAS} = publicprojects::{c.lib};

int main() {{
{indent(body)}
}}"""


def lang(c):
    ty = "identifier"
    a = ALIAS
    repo = lc.REPOSITORY.format(name=c.pkg)
    return {
        "lang": "C++",
        "fence": "cpp",
        "title": c.pkg,
        "install": f"""The library is a single header, `include/{include_path(c)}`: copy it into your
project, or let CMake fetch it and link the target `publicprojects::{c.lib}`:

```cmake
include(FetchContent)
FetchContent_Declare({c.lib}
  GIT_REPOSITORY {repo}.git
  GIT_TAG v{rs.VERSION})
FetchContent_MakeAvailable({c.lib})
target_link_libraries(your_target PRIVATE publicprojects::{c.lib})
```

After `cmake --install`, `find_package({c.lib} CONFIG REQUIRED)` provides the same target.""",
        "requirement": f"The library needs C++{CXX_STANDARD} or later and only the standard library. Include it as `#include <{include_path(c)}>`; everything is in the namespace `publicprojects::{c.lib}`, so it can be used alongside the other identifier libraries of this family.",
        "quick": f"""#include <{include_path(c)}>

namespace {a} = publicprojects::{c.lib};

// A well-formed value passes.
{a}::validate({s(c.example)}); // std::nullopt
{a}::is_valid({s(c.example)}); // true

// A malformed value fails with the rule it broke.
{a}::validate({s(c.bad)}); // {a}::error_kind::characters""",
        "tutorial": [(t, readme_snippet(c, b)) for t, b in tutorial(c)],
        "result": lambda r: "std::nullopt" if r == "Ok" else kind_id(r),
        "kind": kind_id,
        "api_rows": [
            ["`validate(std::string_view) -> std::optional<error_kind>`", "Check a value; on failure, name the rule it broke."],
            ["`is_valid(std::string_view) -> bool`", "Check a value when only yes or no matters."],
            ["`compact(std::string_view) -> std::string`", "The normalized form that is validated and stored."],
            [f"`{ty}`", "A validated value: `parse` (throws), `try_parse` (returns `std::optional`), `value`, `==`, `!=`, `<`, `<=`, `>`, `>=`, `std::hash`."],
            ["`error_kind`", "`characters`, `length`, `checksum`, `date`, `structure`; `describe(error_kind)` gives a fixed description."],
            ["`identifier_error`", "Thrown by `identifier::parse`; derives from `std::invalid_argument`; `kind()` names the rule broken."],
        ] + ([["`luhn_check_passes(std::string_view) -> bool`", "Advisory Luhn check; a failure does not make the value invalid."]]
             if "luhn_check_passes" in c.cpp_public else []),
        "null_note": "Every function is total over strings: only `identifier::parse` throws, and only `identifier_error` (or `std::bad_alloc`). The input is read as bytes, as Rust reads a `&str`; UTF-8 is expected but never required. Full documentation is in the header's Doxygen comments.",
        "design": [
            "**Header-only.** One header, no dependencies beyond the C++17 standard library, no macros, no global state; private helpers live in the namespace `detail`.",
            f"**Strict.** Built and tested with `{WARNINGS}`, and again under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests that never consult the locale, as the Rust crate's.",
        ],
        "development": f"make test   # strict warnings, then AddressSanitizer and UBSan; unit tests, worked examples and the README examples\ncmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake",
        "doc_word": "Doxygen comments",
        "package_id": c.pkg,
        "source": f"include/{include_path(c)}",
        "names": {
            "compact_sig": "std::string compact(std::string_view value)",
            "null_clause": "; never throws except std::bad_alloc",
            "idempotent": "compact(compact(x)) == compact(x)",
            "validate_sig": "std::optional<error_kind> validate(std::string_view value)",
            "valid_means": "`std::nullopt`",
            "rust_map": "`Ok(())` ↔ `std::nullopt`, `Err(Error::K)` ↔ `error_kind::k`",
        },
        "contract": [
            "`validate` returns either `std::nullopt` or one `error_kind`.",
            "`is_valid(x)` is true exactly when `validate(x)` is `std::nullopt`.",
            f"`{ty}::parse(x)` throws `identifier_error` with `kind()` `e` exactly when `validate(x)` returns `e`; otherwise it returns an `{ty}` holding `compact(x)`. `{ty}::try_parse(x)` returns `std::nullopt` instead of throwing.",
            f"`{ty}::value()` is the compact form; two values compare equal when their compact forms are equal, and order as their compact forms do.",
            "`describe(k)` and `identifier_error::what()` give the fixed description of the kind, never any part of the input.",
        ],
    }


def split_public(code):
    """The section's code before `// PUBLIC` (private, in namespace detail) and after it (public)."""
    private, sep, public = code.partition("// PUBLIC\n")
    return private.rstrip() + "\n", public.strip()


def source(c, cdef, helpers, order):
    i = c.info
    private, public = split_public(cdef["code"])
    if not re.search(r"\bstd::string compact_unchecked\(", private):
        private += "\n/// Separators removed; see publicprojects::" + c.lib + "::compact.\ninline std::string compact_unchecked(std::string_view value) {\n    return strip_separators(value);\n}\n"
    helper_code = "\n".join(lc.used_helper_code(private + "\n" + public, helpers, order))
    guard = f"PUBLICPROJECTS_{c.lib.upper()}_HPP"
    errs = "\n".join(bullet(f"error_kind::{k.lower()}: {rs.ERROR_GUIDE[k]}.") for k in c.errors)
    kinds = ",\n\n".join(f"{doc(f'{k}: ' + lc.kind_doc(k, c.errors), '    /// ')}\n    {k.lower()}" for k in lc.KINDS)
    describe = "\n".join(f"    case error_kind::{k.lower()}:\n        return {s(t)};" for k, _, t in rs.ERRORS)
    ex, cex = s(c.example), s(c.compact_example)
    public_block = ""
    if public:
        public_block = f"""
// ---------------------------------------------------------------------------------------------
// Further public functions of this identifier.

{public}
"""
    return f'''/// @file
{doc(f"@brief Validate the {i['name_en']} of {i['country_en']} ({i['name']}).")}
///
{doc(i['description'])}
///
{doc(rs.md_doc(c.meta['doc'], 'luhn_check_passes'))}
///
/// The rules are tried in order and the first one broken is reported:
///
{errs}
///
/// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
/// that passes is well formed; it does not prove that the identifier was issued.
///
{doc(f"This header is the C++ twin of the Rust crate {c.crate}: same rules, same error kinds, same worked examples. The contract is in spec/index.md. It needs C++17 and nothing beyond the standard library.")}
///
/// @code
/// namespace {ALIAS} = publicprojects::{c.lib};
/// {ALIAS}::validate({ex});                    // std::nullopt
/// {ALIAS}::identifier::parse({ex}).value();   // {cex}
/// @endcode

#ifndef {guard}
#define {guard}

#include <cstddef>
#include <cstdint>
#include <functional>
#include <initializer_list>
#include <limits>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

/// @brief Validators for national identifiers; each identifier has its own nested namespace.
namespace publicprojects {{

{doc(f"@brief The {i['name_en']} ({i['country_en']}): validate, compact and parse.")}
namespace {c.lib} {{

/// @brief Why an identifier failed validation: which rule it broke.
///
/// The kinds are the same in every identifier library of this family, and match the Rust
/// crates' Error variants. Neither a kind nor its description contains any part of the input,
/// so both are safe to log.
enum class error_kind {{
{kinds},
}};

/// @brief A short lower-case description of the rule, the same text as the Rust crate's Display.
///
/// @param kind the rule broken
/// @return the fixed description, such as "the check digit or check letter does not match"; it
///     never contains any part of the input
[[nodiscard]] constexpr std::string_view describe(error_kind kind) noexcept {{
    switch (kind) {{
{describe}
    }}
    return "unknown error kind";
}}

/// @brief Thrown by identifier::parse for a value that validate rejects.
///
/// kind() names the rule broken and what() is that rule's describe text; neither contains any
/// part of the input, so the exception is safe to log.
class identifier_error : public std::invalid_argument {{
public:
    /// @brief Makes the exception for one rule.
    /// @param rule the rule the value broke
    explicit identifier_error(error_kind rule)
        : std::invalid_argument(std::string(describe(rule))), kind_(rule) {{}}

    /// @brief The rule the value broke.
    /// @return the error kind
    [[nodiscard]] error_kind kind() const noexcept {{ return kind_; }}

private:
    error_kind kind_;
}};

/// @brief Implementation details: the validator and the helpers it uses. Not part of the API.
///
/// The validator receives the compact form and applies the scheme's rules in order, returning
/// the first rule broken, or std::nullopt when every rule passes. It returns exactly what the
/// Rust crate's validator returns for the same input. Each identifier library carries its own
/// copy of the helpers it uses, so the libraries share no code and have no dependencies.
namespace detail {{

{helper_code.rstrip()}

{private.rstrip()}

}}  // namespace detail

{doc(f"@brief Validates a {i['name_en']} ({i['country_en']}).")}
///
/// The value is first reduced to its compact() form; the rules then run in order and the first
/// one broken is returned. The errors this identifier can report, in that order:
///
{errs}
///
/// @param value the identifier as typed or stored, with or without separators; read as bytes
/// @return std::nullopt when every rule passes, otherwise the first rule broken. A passing
///     value is well formed; it is not proof that the identifier was issued.
[[nodiscard]] inline std::optional<error_kind> validate(std::string_view value) {{
    // Separators are removed first, then the identifier's own rules run on what remains.
    return detail::validate_compact(detail::compact_unchecked(value));
}}

/// @brief True when validate() accepts the identifier.
/// @param value the identifier as typed or stored
/// @return whether the identifier is well formed
[[nodiscard]] inline bool is_valid(std::string_view value) {{
    return !validate(value).has_value();
}}

{doc("@brief " + c.compact_rule)}
///
/// validate() calls this first, and identifier stores its result. It never fails on a string:
/// validation, not normalization, decides whether a value is acceptable. Applying it twice gives
/// the same result as applying it once.
///
/// @param value the identifier as typed or stored
/// @return the compact form
[[nodiscard]] inline std::string compact(std::string_view value) {{
    return detail::compact_unchecked(value);
}}

{doc(f"@brief A {i['name_en']} ({i['country_en']}) that has passed validate(), held in its compact() form.")}
///
/// The constructor is private: the only ways to make a value are parse() and try_parse(), and
/// both validate first, so holding one proves the value is well formed (a moved-from value is
/// empty). Comparison uses the compact form, so two spellings of one identifier are equal.
class identifier {{
public:
    /// @brief Validates the identifier and keeps its compact() form.
    /// @param value the identifier as typed or stored
    /// @return the validated identifier
    /// @throws identifier_error naming the first rule broken
    static identifier parse(std::string_view value) {{
        if (const auto error = validate(value)) {{
            throw identifier_error(*error);
        }}
        return identifier(detail::compact_unchecked(value));
    }}

    /// @brief Like parse(), but returns std::nullopt instead of throwing for an invalid value.
    /// @param value the identifier as typed or stored
    /// @return the validated identifier, or std::nullopt
    [[nodiscard]] static std::optional<identifier> try_parse(std::string_view value) {{
        if (!is_valid(value)) {{
            return std::nullopt;
        }}
        return identifier(detail::compact_unchecked(value));
    }}

    /// @brief The identifier in its compact() form.
    /// @return the compact form
    [[nodiscard]] const std::string& value() const noexcept {{ return value_; }}

    /// @brief Equal when both hold the same compact form.
    friend bool operator==(const identifier& a, const identifier& b) noexcept {{ return a.value_ == b.value_; }}
    /// @brief Not equal when the compact forms differ.
    friend bool operator!=(const identifier& a, const identifier& b) noexcept {{ return a.value_ != b.value_; }}
    /// @brief Orders by the compact form.
    friend bool operator<(const identifier& a, const identifier& b) noexcept {{ return a.value_ < b.value_; }}
    /// @brief Orders by the compact form.
    friend bool operator<=(const identifier& a, const identifier& b) noexcept {{ return a.value_ <= b.value_; }}
    /// @brief Orders by the compact form.
    friend bool operator>(const identifier& a, const identifier& b) noexcept {{ return a.value_ > b.value_; }}
    /// @brief Orders by the compact form.
    friend bool operator>=(const identifier& a, const identifier& b) noexcept {{ return a.value_ >= b.value_; }}

private:
    explicit identifier(std::string compact_value) : value_(std::move(compact_value)) {{}}

    std::string value_;
}};
{public_block}
}}  // namespace {c.lib}
}}  // namespace publicprojects

namespace std {{

/// @brief Hashes an identifier by its compact form, so it can key an unordered container.
template <>
struct hash<publicprojects::{c.lib}::identifier> {{
    /// @brief The hash of the compact form.
    /// @param id the identifier
    /// @return the hash
    std::size_t operator()(const publicprojects::{c.lib}::identifier& id) const noexcept {{
        return std::hash<std::string>{{}}(id.value());
    }}
}};

}}  // namespace std

#endif  // {guard}
'''


def tests(c, cdef):
    ex, bad, cex = code_str(c.example), code_str(c.bad), code_str(c.compact_example)
    worked = "\n".join(f"    {{{code_str(v)}, {'std::nullopt' if r == 'Ok' else kind_id(r)}}}," for v, r in c.examples)
    extra = cdef["tests"]
    extra_names = re.findall(r"^void (test_\w+)\(\)", extra, flags=re.M)
    readme = tutorial(c, lambda v: code_str(v, ""))
    readme_fns = "\n\n".join(
        f"// README: {t}\nvoid readme_example_{n}() {{\n    namespace {ALIAS} = publicprojects::{c.lib};\n{indent(b)}\n}}"
        for n, (t, b) in enumerate(readme, 1))
    calls = ["test_example_is_valid_and_every_constructor_agrees", "test_worked_examples", "test_compact_is_idempotent",
             "test_validation_is_total", "test_errors_name_the_rule_and_never_echo_the_input"]
    calls += [f"readme_example_{n}" for n in range(1, len(readme) + 1)] + extra_names
    extra_block = f"\n// Scheme-specific cases, ported from the Rust crate's tests.\n\n{extra}\n" if extra else ""
    return f'''// Tests for publicprojects::{c.lib}: the worked examples of spec/index.md, the properties every
// identifier library of this family shares, the README examples and the scheme-specific cases
// ported from the Rust crate. A plain program with no test framework: it prints each failure and
// exits non-zero if there was any.

#undef NDEBUG
#include <{include_path(c)}>

#include <cassert>
#include <cstdio>
#include <exception>
#include <functional>
#include <optional>
#include <stdexcept>
#include <string>
#include <string_view>
#include <unordered_set>
#include <utility>
#include <vector>

// Defined in second_unit.cpp, which includes the header too: linking both proves that every
// function in the header is inline.
bool second_unit_is_valid(std::string_view value);

namespace {{

using namespace publicprojects::{c.lib};
using namespace std::string_literals;
using namespace std::string_view_literals;

int failures = 0;

// CHECK records a failure, with its line, and carries on.
#define CHECK(condition) check((condition), #condition, __LINE__)

void check(bool ok, const char* text, int line) {{
    if (!ok) {{
        ++failures;
        std::fprintf(stderr, "test_{c.lib}.cpp:%d: CHECK failed: %s\\n", line, text);
    }}
}}

// The name of a result, for failure messages.
const char* name(std::optional<error_kind> result) {{
    if (!result) {{
        return "valid";
    }}
    switch (*result) {{
    case error_kind::characters:
        return "characters";
    case error_kind::length:
        return "length";
    case error_kind::checksum:
        return "checksum";
    case error_kind::date:
        return "date";
    case error_kind::structure:
        return "structure";
    }}
    return "?";
}}

// expect asserts the result of validate for one value; std::nullopt means valid.
void expect(std::string_view value, std::optional<error_kind> want) {{
    const auto got = validate(value);
    if (got != want) {{
        ++failures;
        std::fprintf(stderr, "validate(\\"%.*s\\") = %s, want %s\\n", static_cast<int>(value.size()), value.data(),
                     name(got), name(want));
    }}
}}

struct worked_example {{
    std::string_view value;
    std::optional<error_kind> want;
}};

// Every worked example in spec/index.md, with its documented result (std::nullopt when valid).
const worked_example worked[] = {{
{worked}
}};

// The characters of UTF-8 text, each as its own string.
std::vector<std::string> characters_of(std::string_view s) {{
    std::vector<std::string> out;
    for (char c : s) {{
        if (out.empty() || (static_cast<unsigned char>(c) & 0xC0) != 0x80) {{
            out.emplace_back();
        }}
        out.back().push_back(c);
    }}
    return out;
}}

void test_example_is_valid_and_every_constructor_agrees() {{
    expect({ex}, std::nullopt);
    CHECK(is_valid({ex}));
    CHECK(second_unit_is_valid({ex}));
    const identifier id = identifier::parse({ex});
    CHECK(id.value() == compact({ex}));
    CHECK(id.value() == {cex});
    const identifier again = identifier::parse(compact({ex}));
    CHECK(id == again && !(id != again) && !(id < again) && id <= again && !(id > again) && id >= again);
    const auto tried = identifier::try_parse({ex});
    CHECK(tried.has_value() && *tried == id);
    CHECK(std::hash<identifier>{{}}(id) == std::hash<identifier>{{}}(again));
    std::unordered_set<identifier> set{{id, again}};
    CHECK(set.size() == 1);
}}

void test_worked_examples() {{
    for (const auto& w : worked) {{
        expect(w.value, w.want);
        CHECK(is_valid(w.value) == !w.want.has_value());
        CHECK(second_unit_is_valid(w.value) == !w.want.has_value());
        const auto tried = identifier::try_parse(w.value);
        CHECK(tried.has_value() == !w.want.has_value());
        try {{
            const identifier id = identifier::parse(w.value);
            CHECK(!w.want.has_value() && id.value() == compact(w.value));
        }} catch (const identifier_error& e) {{
            CHECK(w.want.has_value() && e.kind() == *w.want);
        }}
    }}
}}

void test_compact_is_idempotent() {{
    for (const auto& w : worked) {{
        const std::string once = compact(w.value);
        CHECK(compact(once) == once);
        expect(once, w.want);
    }}
}}

void test_validation_is_total() {{
    const std::vector<std::string> chars = characters_of({ex});
    const std::string replacements[] = {{"\\303\\251"s, "\\342\\202\\254"s, "\\360\\235\\237\\230"s, std::string(1, '\\0'), "a"s, "Z"s, "-"s, " "s}};
    for (std::size_t i = 0; i < chars.size(); ++i) {{
        for (const std::string& r : replacements) {{
            std::string value;
            for (std::size_t j = 0; j < chars.size(); ++j) {{
                value += j == i ? r : chars[j];
            }}
            static_cast<void>(validate(value));
            static_cast<void>(compact(value));
            static_cast<void>(identifier::try_parse(value));
        }}
    }}
    const std::string wide[] = {{"\\303\\251"s, "\\303\\237"s, "\\303\\221"s, "\\360\\235\\237\\230"s}};
    for (std::size_t i = 0; i + 1 < chars.size(); ++i) {{
        for (const std::string& r : wide) {{
            std::string value;
            for (std::size_t j = 0; j < chars.size(); ++j) {{
                if (j == i) {{
                    value += r;
                }} else if (j != i + 1) {{
                    value += chars[j];
                }}
            }}
            static_cast<void>(validate(value));
        }}
    }}
    const std::string units[] = {{"0"s, "9"s, "A"s, "\\303\\251"s, "\\342\\202\\254"s, "\\302\\247"s}};
    for (std::size_t n = 0; n < 40; ++n) {{
        for (const std::string& unit : units) {{
            std::string value;
            for (std::size_t k = 0; k < n; ++k) {{
                value += unit;
            }}
            static_cast<void>(validate(value));
            static_cast<void>(compact(value));
        }}
    }}
    // Long input, overlong/control bytes, and bytes that are not UTF-8 at all, are strings too.
    static_cast<void>(validate(std::string(100000, '9')));
    static_cast<void>(validate("\\377\\376"sv));
    static_cast<void>(compact("\\377\\376"sv));
    for (const std::string_view edge : {{"\\300\\240"sv, "\\340\\200\\240"sv, "\\360\\200\\200\\240"sv,
                                         "\\355\\240\\200"sv, "\\364\\220\\200\\200"sv,
                                         std::string_view("\\0\\x01\\x1f\\x2f\\x80\\xff", 6)}}) {{
        static_cast<void>(validate(edge));
        static_cast<void>(compact(edge));
        static_cast<void>(identifier::try_parse(edge));
    }}
    static_cast<void>(validate(""sv));
}}

void test_errors_name_the_rule_and_never_echo_the_input() {{
    const auto error = validate({bad});
    CHECK(error == error_kind::characters);
    try {{
        static_cast<void>(identifier::parse({bad}));
        CHECK(false);
    }} catch (const std::invalid_argument& e) {{
        const std::string_view what = e.what();
        CHECK(what == {code_str(lc.MESSAGES["Characters"])});
        CHECK(what.find("\\302\\247") == std::string_view::npos);
        const auto* typed = dynamic_cast<const identifier_error*>(&e);
        CHECK(typed != nullptr && typed->kind() == error_kind::characters);
    }}
    CHECK(describe(error_kind::checksum) == "the check digit or check letter does not match"sv);
    const error_kind kinds[] = {{error_kind::characters, error_kind::length, error_kind::checksum, error_kind::date,
                               error_kind::structure}};
    for (std::size_t i = 0; i < 5; ++i) {{
        CHECK(static_cast<std::size_t>(kinds[i]) == i);
        CHECK(!describe(kinds[i]).empty() && describe(kinds[i]) != "unknown error kind"sv);
        CHECK(std::string_view(identifier_error(kinds[i]).what()) == describe(kinds[i]));
    }}
}}

// The README's code examples, generated from the same snippets as the README, so that the README
// cannot drift from the code.

{readme_fns}
{extra_block}
}}  // namespace

int main() {{
    const std::pair<const char*, void (*)()> tests[] = {{
{chr(10).join(f'        {{"{n}", {n}}},' for n in calls)}
    }};
    for (const auto& [test_name, run] : tests) {{
        try {{
            run();
        }} catch (const std::exception& e) {{
            ++failures;
            std::fprintf(stderr, "%s threw: %s\\n", test_name, e.what());
        }}
    }}
    if (failures != 0) {{
        std::fprintf(stderr, "{c.lib}: %d failures\\n", failures);
        return 1;
    }}
    std::printf("{c.lib}: all %zu tests passed\\n", sizeof tests / sizeof tests[0]);
    return 0;
}}
'''


def second_unit(c):
    return f'''// A second translation unit that includes the header. The test program links it with
// test_{c.lib}.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <{include_path(c)}>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {{
    return publicprojects::{c.lib}::is_valid(value);
}}
'''


def makefile(c):
    return f'''# Build and run the tests twice: with strict warnings as errors, then under AddressSanitizer and
# UndefinedBehaviorSanitizer. Usage: make test (or just make); make clean.
# EXTRA_CXXFLAGS adds flags to both builds, for example EXTRA_CXXFLAGS=-Wdocumentation with clang.

STD = -std=c++{CXX_STANDARD}
WARNINGS = {WARNINGS}
CXXFLAGS = -O2
SANITIZE = -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer -fno-sanitize-recover=all
EXTRA_CXXFLAGS =
HEADER = include/{include_path(c)}
SOURCES = tests/test_{c.lib}.cpp tests/second_unit.cpp
OUT = build/make

.PHONY: all test clean

all: test

test: $(OUT)/test $(OUT)/test-sanitize
\t$(OUT)/test
\t$(OUT)/test-sanitize

$(OUT)/test: $(SOURCES) $(HEADER)
\t@mkdir -p $(OUT)
\t$(CXX) $(STD) $(WARNINGS) $(CXXFLAGS) $(EXTRA_CXXFLAGS) -Iinclude $(SOURCES) -o $@

$(OUT)/test-sanitize: $(SOURCES) $(HEADER)
\t@mkdir -p $(OUT)
\t$(CXX) $(STD) $(WARNINGS) $(SANITIZE) $(EXTRA_CXXFLAGS) -Iinclude $(SOURCES) -o $@

clean:
\trm -rf build
'''


def cmakelists(c):
    i = c.info
    desc = f"Validate the {i['name_en']} of {i['country_en']}".replace('"', "'")
    warn = " ".join(WARNINGS.split())
    return f'''cmake_minimum_required(VERSION {CMAKE_MINIMUM})

project({c.lib}
  VERSION {rs.VERSION}
  DESCRIPTION "{desc}"
  HOMEPAGE_URL "{lc.REPOSITORY.format(name=c.pkg)}"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::{c.lib} to get the include path and C++{CXX_STANDARD}.
add_library({c.lib} INTERFACE)
add_library(publicprojects::{c.lib} ALIAS {c.lib})
target_include_directories({c.lib} INTERFACE
  $<BUILD_INTERFACE:${{CMAKE_CURRENT_SOURCE_DIR}}/include>
  $<INSTALL_INTERFACE:${{CMAKE_INSTALL_INCLUDEDIR}}>)
target_compile_features({c.lib} INTERFACE cxx_std_{CXX_STANDARD})

# cmake --install puts the header and a package configuration in place, so that
# find_package({c.lib} CONFIG REQUIRED) provides publicprojects::{c.lib}.
install(TARGETS {c.lib} EXPORT {c.lib}-targets)
install(DIRECTORY include/ DESTINATION ${{CMAKE_INSTALL_INCLUDEDIR}})
install(EXPORT {c.lib}-targets
  FILE {c.lib}Config.cmake
  NAMESPACE publicprojects::
  DESTINATION ${{CMAKE_INSTALL_LIBDIR}}/cmake/{c.lib})

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_{c.lib} tests/test_{c.lib}.cpp tests/second_unit.cpp)
    target_link_libraries(test_{c.lib} PRIVATE publicprojects::{c.lib})
    set_target_properties(test_{c.lib} PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_{c.lib} PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_{c.lib} PRIVATE {warn})
    endif()
    add_test(NAME test_{c.lib} COMMAND test_{c.lib})
  endif()
endif()
'''


def main():
    defs = lc.load_sections(HERE / "defs", "cpp")
    helpers, order = lc.load_helpers(HERE / "helpers.hpp")
    count = 0
    for c, name in lc.contexts(defs, sys.argv[1:]):
        c.pkg = f"{c.crate}-with-cpp"
        c.cpp_public = split_public(defs[name]["code"])[1]
        out = lc.package_dir(c.crate, "cpp")
        L = lang(c)
        lc.write(out / "include" / "publicprojects" / f"{c.lib}.hpp", source(c, defs[name], helpers, order))
        lc.write(out / "tests" / f"test_{c.lib}.cpp", tests(c, defs[name]))
        lc.write(out / "tests" / "second_unit.cpp", second_unit(c))
        lc.write(out / "CMakeLists.txt", cmakelists(c))
        lc.write(out / "Makefile", makefile(c))
        lc.write(out / ".gitignore", "/build/\n")
        lc.write(out / ".github" / "workflows" / "ci.yml", lc.ci_workflow("cpp"))
        lc.write(out / "README.md", lc.readme(c, L))
        lc.write(out / "spec" / "index.md", lc.spec(c, L))
        lc.copy_license(out)
        count += 1
    print(f"generated {count} C++ packages")


if __name__ == "__main__":
    main()
