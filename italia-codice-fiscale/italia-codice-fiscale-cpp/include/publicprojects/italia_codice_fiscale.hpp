/// @file
/// @brief Validate the Italian Fiscal Code (CF) of Italy (Codice Fiscale (CF)).
///
/// Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
/// letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
/// for women), place of birth (4-character Belfiore code), and a final check letter. Example:
/// RSSMRA62B25E205I.
///
/// Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
/// the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
/// tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
/// back before the date is checked.
///
/// The rules are tried in order and the first one broken is reported:
///
///  - error_kind::characters: a character outside the identifier's alphabet, such as a letter where
///    only digits belong, a lower-case letter, or a symbol.
///  - error_kind::length: too few or too many characters once separators are removed.
///  - error_kind::structure: a rule of the scheme is broken, such as an unassigned prefix, a
///    reserved block, a region code that does not exist, or a serial that is never issued.
///  - error_kind::date: the embedded date of birth is not a real calendar date.
///  - error_kind::checksum: the check digit or check letter does not match the rest of the number,
///    which usually means a typing mistake.
///
/// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
/// that passes is well formed; it does not prove that the identifier was issued.
///
/// This header is the C++ twin of the Rust crate italia-codice-fiscale: same rules, same error
/// kinds, same worked examples. The contract is in spec/index.md. It needs C++17 and nothing beyond
/// the standard library.
///
/// @code
/// namespace id = publicprojects::italia_codice_fiscale;
/// id::validate("RSSMRA85T10A562S");                    // std::nullopt
/// id::identifier::parse("RSSMRA85T10A562S").value();   // "RSSMRA85T10A562S"
/// @endcode

#ifndef PUBLICPROJECTS_ITALIA_CODICE_FISCALE_HPP
#define PUBLICPROJECTS_ITALIA_CODICE_FISCALE_HPP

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
namespace publicprojects {

/// @brief The Italian Fiscal Code (CF) (Italy): validate, compact and parse.
namespace italia_codice_fiscale {

/// @brief Why an identifier failed validation: which rule it broke.
///
/// The kinds are the same in every identifier library of this family, and match the Rust
/// crates' Error variants. Neither a kind nor its description contains any part of the input,
/// so both are safe to log.
enum class error_kind {
    /// Characters: Characters that cannot appear in this identifier. For this identifier: a
    /// character outside the identifier's alphabet, such as a letter where only digits belong, a
    /// lower-case letter, or a symbol.
    characters,

    /// Length: The wrong number of characters. For this identifier: too few or too many characters
    /// once separators are removed.
    length,

    /// Checksum: The check digit or check letter does not match. For this identifier: the check
    /// digit or check letter does not match the rest of the number, which usually means a typing
    /// mistake.
    checksum,

    /// Date: An embedded date of birth that is not a real calendar date. For this identifier: the
    /// embedded date of birth is not a real calendar date.
    date,

    /// Structure: Another structural rule of the scheme (an unassigned prefix, a reserved block, an
    /// impossible serial). For this identifier: a rule of the scheme is broken, such as an
    /// unassigned prefix, a reserved block, a region code that does not exist, or a serial that is
    /// never issued.
    structure,
};

/// @brief A short lower-case description of the rule, the same text as the Rust crate's Display.
///
/// @param kind the rule broken
/// @return the fixed description, such as "the check digit or check letter does not match"; it
///     never contains any part of the input
[[nodiscard]] constexpr std::string_view describe(error_kind kind) noexcept {
    switch (kind) {
    case error_kind::characters:
        return "characters that cannot appear in this identifier";
    case error_kind::length:
        return "the wrong number of characters";
    case error_kind::checksum:
        return "the check digit or check letter does not match";
    case error_kind::date:
        return "an embedded date that is not a real calendar date";
    case error_kind::structure:
        return "a structural rule of the scheme is broken";
    }
    return "unknown error kind";
}

/// @brief Thrown by identifier::parse for a value that validate rejects.
///
/// kind() names the rule broken and what() is that rule's describe text; neither contains any
/// part of the input, so the exception is safe to log.
class identifier_error : public std::invalid_argument {
public:
    /// @brief Makes the exception for one rule.
    /// @param rule the rule the value broke
    explicit identifier_error(error_kind rule)
        : std::invalid_argument(std::string(describe(rule))), kind_(rule) {}

    /// @brief The rule the value broke.
    /// @return the error kind
    [[nodiscard]] error_kind kind() const noexcept { return kind_; }

private:
    error_kind kind_;
};

/// @brief Implementation details: the validator and the helpers it uses. Not part of the API.
///
/// The validator receives the compact form and applies the scheme's rules in order, returning
/// the first rule broken, or std::nullopt when every rule passes. It returns exactly what the
/// Rust crate's validator returns for the same input. Each identifier library carries its own
/// copy of the helpers it uses, so the libraries share no code and have no dependencies.
namespace detail {

/// True when the byte `c` is an ASCII digit.
inline bool is_ascii_digit(char c) noexcept {
    return c >= '0' && c <= '9';
}

/// True when the byte `c` is an ASCII upper-case letter.
inline bool is_ascii_upper(char c) noexcept {
    return c >= 'A' && c <= 'Z';
}

/// The value of a byte as a decimal digit: wrapping unsigned `c - '0'`, matching Rust's
/// `wrapping_sub(b'0')` so non-digit bytes never go negative.
inline long long digit_value(char c) noexcept {
    return static_cast<long long>(static_cast<unsigned char>(static_cast<unsigned char>(c) - static_cast<unsigned char>('0')));
}

/// True when `s` is non-empty and every byte is an ASCII upper-case letter.
inline bool is_upper(std::string_view s) noexcept {
    if (s.empty()) {
        return false;
    }
    for (char c : s) {
        if (!is_ascii_upper(c)) {
            return false;
        }
    }
    return true;
}

/// True when `s` is non-empty and every byte is an ASCII digit or upper-case letter.
inline bool is_upper_alnum(std::string_view s) noexcept {
    if (s.empty()) {
        return false;
    }
    for (char c : s) {
        if (!is_ascii_digit(c) && !is_ascii_upper(c)) {
            return false;
        }
    }
    return true;
}

/// True when year, month (1 to 12) and day name a real calendar day; the year is a full year.
inline bool is_calendar_date(long long year, long long month, long long day) noexcept {
    const bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    long long last = 0;
    switch (month) {
    case 1: case 3: case 5: case 7: case 8: case 10: case 12:
        last = 31;
        break;
    case 4: case 6: case 9: case 11:
        last = 30;
        break;
    case 2:
        last = leap ? 29 : 28;
        break;
    default:
        return false;
    }
    return day >= 1 && day <= last;
}

/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
inline bool is_month_day(long long month, long long day) noexcept {
    return is_calendar_date(2000, month, day);
}

/// The index of byte `c` in `table`, or -1 when it is not there.
inline long long index_in(std::string_view table, char c) noexcept {
    for (std::size_t i = 0; i < table.size(); ++i) {
        if (table[i] == c) {
            return static_cast<long long>(i);
        }
    }
    return -1;
}
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    static constexpr std::string_view omocodia = "LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    static constexpr std::string_view months = "ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    static constexpr long long odd[26] = {
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    };
    // Only digits and upper-case letters may appear (else Characters).
    if (!is_upper_alnum(s)) {
        return error_kind::characters;
    }
    // Always sixteen characters (else Length).
    if (s.size() != 16) {
        return error_kind::length;
    }
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    const auto numeric = [](char c) { return is_ascii_digit(c) || index_in(omocodia, c) >= 0; };
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    const bool shape = is_upper(s.substr(0, 6)) && numeric(s[6]) && numeric(s[7]) &&
                       is_ascii_upper(s[8]) && numeric(s[9]) && numeric(s[10]) &&
                       is_ascii_upper(s[11]) && numeric(s[12]) && numeric(s[13]) &&
                       numeric(s[14]) && is_ascii_upper(s[15]);
    if (!shape) {
        return error_kind::structure;
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement.
    const auto digit = [](char c) {
        const long long i = index_in(omocodia, c);
        return i >= 0 ? i : digit_value(c);
    };
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    const long long month = index_in(months, s[8]);
    if (month < 0) {
        return error_kind::date;
    }
    // Positions 10-11 are the day of birth.
    long long day = digit(s[9]) * 10 + digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!is_month_day(month + 1, day)) {
        return error_kind::date;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the odd table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    long long sum = 0;
    for (std::size_t i = 0; i < 15; ++i) {
        const char c = s[i];
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        const long long value = is_ascii_digit(c) ? digit_value(c) : static_cast<long long>(c) - 'A';
        sum += i % 2 == 0 ? odd[static_cast<std::size_t>(value)] : value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    if (static_cast<long long>(s[15]) - 'A' == sum % 26) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
inline std::string compact_unchecked(std::string_view value) {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    std::string out;
    out.reserve(value.size());
    for (char c : value) {
        if (c != ' ') {
            out.push_back(c);
        }
    }
    return out;
}

}  // namespace detail

/// @brief Validates a Italian Fiscal Code (CF) (Italy).
///
/// The value is first reduced to its compact() form; the rules then run in order and the first
/// one broken is returned. The errors this identifier can report, in that order:
///
///  - error_kind::characters: a character outside the identifier's alphabet, such as a letter where
///    only digits belong, a lower-case letter, or a symbol.
///  - error_kind::length: too few or too many characters once separators are removed.
///  - error_kind::structure: a rule of the scheme is broken, such as an unassigned prefix, a
///    reserved block, a region code that does not exist, or a serial that is never issued.
///  - error_kind::date: the embedded date of birth is not a real calendar date.
///  - error_kind::checksum: the check digit or check letter does not match the rest of the number,
///    which usually means a typing mistake.
///
/// @param value the identifier as typed or stored, with or without separators; read as bytes
/// @return std::nullopt when every rule passes, otherwise the first rule broken. A passing
///     value is well formed; it is not proof that the identifier was issued.
[[nodiscard]] inline std::optional<error_kind> validate(std::string_view value) {
    // Separators are removed first, then the identifier's own rules run on what remains.
    return detail::validate_compact(detail::compact_unchecked(value));
}

/// @brief True when validate() accepts the identifier.
/// @param value the identifier as typed or stored
/// @return whether the identifier is well formed
[[nodiscard]] inline bool is_valid(std::string_view value) {
    return !validate(value).has_value();
}

/// @brief The identifier as the validator reads it: separators removed (removes spaces only);
/// nothing else is touched.
///
/// validate() calls this first, and identifier stores its result. It never fails on a string:
/// validation, not normalization, decides whether a value is acceptable. Applying it twice gives
/// the same result as applying it once.
///
/// @param value the identifier as typed or stored
/// @return the compact form
[[nodiscard]] inline std::string compact(std::string_view value) {
    return detail::compact_unchecked(value);
}

/// @brief A Italian Fiscal Code (CF) (Italy) that has passed validate(), held in its compact()
/// form.
///
/// The constructor is private: the only ways to make a value are parse() and try_parse(), and
/// both validate first, so holding one proves the value is well formed (a moved-from value is
/// empty). Comparison uses the compact form, so two spellings of one identifier are equal.
class identifier {
public:
    /// @brief Validates the identifier and keeps its compact() form.
    /// @param value the identifier as typed or stored
    /// @return the validated identifier
    /// @throws identifier_error naming the first rule broken
    static identifier parse(std::string_view value) {
        if (const auto error = validate(value)) {
            throw identifier_error(*error);
        }
        return identifier(detail::compact_unchecked(value));
    }

    /// @brief Like parse(), but returns std::nullopt instead of throwing for an invalid value.
    /// @param value the identifier as typed or stored
    /// @return the validated identifier, or std::nullopt
    [[nodiscard]] static std::optional<identifier> try_parse(std::string_view value) {
        if (!is_valid(value)) {
            return std::nullopt;
        }
        return identifier(detail::compact_unchecked(value));
    }

    /// @brief The identifier in its compact() form.
    /// @return the compact form
    [[nodiscard]] const std::string& value() const noexcept { return value_; }

    /// @brief Equal when both hold the same compact form.
    friend bool operator==(const identifier& a, const identifier& b) noexcept { return a.value_ == b.value_; }
    /// @brief Not equal when the compact forms differ.
    friend bool operator!=(const identifier& a, const identifier& b) noexcept { return a.value_ != b.value_; }
    /// @brief Orders by the compact form.
    friend bool operator<(const identifier& a, const identifier& b) noexcept { return a.value_ < b.value_; }
    /// @brief Orders by the compact form.
    friend bool operator<=(const identifier& a, const identifier& b) noexcept { return a.value_ <= b.value_; }
    /// @brief Orders by the compact form.
    friend bool operator>(const identifier& a, const identifier& b) noexcept { return a.value_ > b.value_; }
    /// @brief Orders by the compact form.
    friend bool operator>=(const identifier& a, const identifier& b) noexcept { return a.value_ >= b.value_; }

private:
    explicit identifier(std::string compact_value) : value_(std::move(compact_value)) {}

    std::string value_;
};

}  // namespace italia_codice_fiscale
}  // namespace publicprojects

namespace std {

/// @brief Hashes an identifier by its compact form, so it can key an unordered container.
template <>
struct hash<publicprojects::italia_codice_fiscale::identifier> {
    /// @brief The hash of the compact form.
    /// @param id the identifier
    /// @return the hash
    std::size_t operator()(const publicprojects::italia_codice_fiscale::identifier& id) const noexcept {
        return std::hash<std::string>{}(id.value());
    }
};

}  // namespace std

#endif  // PUBLICPROJECTS_ITALIA_CODICE_FISCALE_HPP
