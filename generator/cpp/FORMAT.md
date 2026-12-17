# C++ validator definitions

`<crate>/defs/cpp.cpp` are the C++ twins of `<crate>/defs/rust.rs` (and of
`<crate>/defs/go.go`): one section per Rust section, same order, same `// ==== name` header.
`generate_cpp.py` takes each package's names, documentation, example, compaction note and worked
examples from the **Rust** def, so the languages cannot drift; from the C++ def it takes only the
code and the extra tests. Each package is a header-only C++17 library,
`include/publicprojects/<lib>.hpp`, in the namespace `publicprojects::<lib>`.

## Section shape

```cpp
// ==== nhs-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (auto e = check_digits(s, {10})) {
        return e;
    }
    const auto d = digits_of(s);
    // Weights 10 down to 2 over the first nine digits, modulo 11.
    const long long remainder = weighted_sum(d, {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    const long long check = remainder == 0 ? 0 : 11 - remainder;
    if (check == 10 || check != d[9]) {
        return error_kind::checksum;
    }
    return std::nullopt;
}
// PUBLIC
/// @brief Optional: public functions, such as luhn_check_passes (see below).
// TESTS
void test_rejects_a_wrong_check_digit() {
    // The last digit is one more than the check digit.
    expect("9434765918", error_kind::checksum);
    // A valid number.
    expect("9434765919", std::nullopt);
}
```

## Rules

- Only the `// ==== name` line is needed as a header.
- The code before `// PUBLIC` (or before `// TESTS` when there is no `// PUBLIC`) is pasted into
  the header's `namespace detail`, after the helpers it uses. Every function there must be
  `inline` (the generated test links two translation units, so a non-inline function fails to
  link). Constant tables are `static constexpr` locals or `inline constexpr` variables.
- `inline std::optional<error_kind> validate_compact(std::string_view s)` returns
  `std::nullopt` when valid, otherwise `error_kind::characters`, `length`, `checksum`, `date` or
  `structure` — exactly what the Rust `validate_compact` returns for the same input, for **every**
  input including non-ASCII and invalid UTF-8; it must never throw (other than `std::bad_alloc`),
  never read out of bounds and never hit undefined behaviour (the tests run under ASan and
  UBSan). `difftest_langs.py` checks this on ~500,000 inputs.
- A Rust section that defines `fn compact` gets
  `inline std::string compact_unchecked(std::string_view value)` with identical results; without
  one, the generator adds `compact_unchecked` returning `strip_separators(value)`. Other private
  helpers keep their Rust names (snake_case).
- A Rust `pub fn` (`luhn_check_passes`) goes after a `// PUBLIC` line: it is pasted into the
  public namespace, after the `identifier` class, as an `inline` function with a Doxygen comment
  (`/// @brief ...`, `/// @param value ...`, `/// @return ...`). It calls private code with the
  `detail::` prefix (`detail::luhn_valid(detail::compact_unchecked(value))`). Mark it
  `[[nodiscard]]`.
- Shared helpers (from `generator/cpp/helpers.hpp`, copied in as needed, all in `detail`):
  `is_ascii_digit(char)`, `is_ascii_upper(char)`, `is_ascii_lower(char)`, `digit_value(char)`
  (`long long`, `c - '0'`), `strip_separators`, `is_digits`, `is_upper`, `is_upper_alnum`,
  `check_digits(s, {lengths...})` (returns `std::optional<error_kind>`), `digits_of`
  (`std::vector<long long>`), `number` (`long long`, saturating), `field`,
  `weighted_sum(digits, {weights...})`, `modulo(s, n)`, `luhn_valid`, `verhoeff_valid`,
  `is_calendar_date(y, m, d)`, `is_month_day(m, d)`, `char_count(s)` (code points, as Rust's
  `s.chars().count()`), `starts_with(s, prefix)` (string_view has none in C++17),
  `one_of(x, {a, b, c})` (`long long`) and `one_of_str(s, {"a", "b"})`. Do not edit helpers.hpp;
  a helper only one section needs is written in that section.
- `std::string_view` is bytes, exactly like Rust's `&str`, so port from the Rust (or the Go twin,
  which has the same byte model and already uses one integer type): `s.len()` is `s.size()`,
  `s.as_bytes()[i]` is `s[i]` (a `char`, which may be negative for non-ASCII bytes: compare with
  character literals or use the helpers, never `<cctype>`), `&s[a..b]` is `s.substr(a, b - a)`,
  `s.chars().count()` is `char_count(s)`. Rust `rem_euclid(n)` is `((x % n) + n) % n`.
- Numbers are `long long` (as Go's `int`), indexes and lengths `std::size_t`. The packages build
  with `-Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow` (and clang's
  `-Wdocumentation` in check.sh): write `static_cast` for every narrowing or sign change, for
  example `static_cast<std::size_t>(r)` to index with a computed `long long`, and
  `static_cast<char>(...)` to append a computed byte. Use `std::size_t` loop variables for
  indexes.
- The header includes `<cstddef> <cstdint> <functional> <initializer_list> <limits> <optional>
  <stdexcept> <string> <string_view> <utility> <vector>`; use nothing else from the standard
  library (write small loops instead of `<algorithm>`).
- Carry over every explanatory `//` comment from the Rust section. Do not write a helper name
  followed by `(` inside a comment (the generator would copy that helper in).
- Tests after `// TESTS` are functions `void test_<rust_test_name>()` (one per Rust test, same
  name with `test_` in front, same comments). They live in an anonymous namespace of the
  generated `tests/test_<lib>.cpp`, which has `using namespace publicprojects::<lib>;` and
  `using namespace std::string_literals; using namespace std::string_view_literals;`, and
  provides `expect(std::string_view value, std::optional<error_kind> want)` (`std::nullopt`
  means valid) and `CHECK(condition)`. The generator calls every `void test_...()` it finds.
  Do not use the generated names `test_example_is_valid_and_every_constructor_agrees`,
  `test_worked_examples`, `test_compact_is_idempotent`, `test_validation_is_total`,
  `test_errors_name_the_rule_and_never_echo_the_input`. For a value with non-ASCII or a NUL,
  write octal escapes with three digits (`"\302\247"sv`), or plain UTF-8 text.

## Workflow

```sh
python3 -I generator/cpp/generate_cpp.py <slug-or-crate>...      # writes <crate>/implementations/cpp/
generator/cpp/check.sh $(python3 -I generator/lang_common.py cpp 1-europe.rs)
python3 -I generator/difftest_langs.py --lang cpp --work cpp-1 <slug-or-crate>...
```
