/// @file
/// @brief Validate the Personal Numerical Code (CNP) of Romania (Cod Numeric Personal (CNP)).
///
/// Thirteen digits: a leading sex/century digit (1 male 1900–1999, 2 female 1900–1999, 3 male
/// 1800–1899, 4 female 1800–1899, 5 male 2000+, 6 female 2000+, 7 male resident, 8 female resident,
/// 9 foreign citizen); date of birth (YYMMDD); two-digit county code (01–52, or 99 for
/// non-Romanians, or 4 followed by a Bucharest sector number); a three-digit serial number; and a
/// check digit computed by weighted multiplication with the constant 279146358279 modulo 11
/// (remainder 10 maps to 1).
///
/// Thirteen digits: a sex-and-century digit (1 to 9), YYMMDD, a county code (01 to 46, 51 or 52)
/// and a serial, and a check from weights 2 7 9 1 4 6 3 5 8 2 7 9 modulo 11 (10 gives 1). A
/// resident's century comes from the first digit (1 and 2 the 1900s, 3 and 4 the 1800s, 5 and 6 the
/// 2000s); a foreign resident's (7, 8, 9) is not encoded.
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
/// This header is the C++ twin of the Rust crate romania-cod-numeric-personal: same rules, same
/// error kinds, same worked examples. The contract is in spec/index.md. It needs C++17 and nothing
/// beyond the standard library.
///
/// @code
/// namespace id = publicprojects::romania_cod_numeric_personal;
/// id::validate("1800101221144");                    // std::nullopt
/// id::identifier::parse("1800101221144").value();   // "1800101221144"
/// @endcode

#ifndef PUBLICPROJECTS_ROMANIA_COD_NUMERIC_PERSONAL_HPP
#define PUBLICPROJECTS_ROMANIA_COD_NUMERIC_PERSONAL_HPP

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

/// @brief The Personal Numerical Code (CNP) (Romania): validate, compact and parse.
namespace romania_cod_numeric_personal {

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

/// The value of a byte as a decimal digit: wrapping unsigned `c - '0'`, matching Rust's
/// `wrapping_sub(b'0')` so non-digit bytes never go negative.
inline long long digit_value(char c) noexcept {
    return static_cast<long long>(static_cast<unsigned char>(static_cast<unsigned char>(c) - static_cast<unsigned char>('0')));
}

/// The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
inline std::string strip_separators(std::string_view value) {
    std::string out;
    out.reserve(value.size());
    for (char c : value) {
        if (c != ' ' && c != '.' && c != '-' && c != '/') {
            out.push_back(c);
        }
    }
    return out;
}

/// True when `s` is non-empty and every byte is an ASCII digit.
inline bool is_digits(std::string_view s) noexcept {
    if (s.empty()) {
        return false;
    }
    for (char c : s) {
        if (!is_ascii_digit(c)) {
            return false;
        }
    }
    return true;
}

/// Every byte a digit (else Characters), and one of the allowed lengths (else Length).
inline std::optional<error_kind> check_digits(std::string_view s, std::initializer_list<std::size_t> lengths) noexcept {
    if (!is_digits(s)) {
        return error_kind::characters;
    }
    for (std::size_t length : lengths) {
        if (s.size() == length) {
            return std::nullopt;
        }
    }
    return error_kind::length;
}

/// The value of each byte of an all-digit string.
inline std::vector<long long> digits_of(std::string_view s) {
    std::vector<long long> digits;
    digits.reserve(s.size());
    for (char c : s) {
        digits.push_back(digit_value(c));
    }
    return digits;
}

/// The decimal value of an all-digit string; a value too large saturates.
inline long long number(std::string_view s) noexcept {
    const long long max = std::numeric_limits<long long>::max();
    long long n = 0;
    for (char c : s) {
        const long long d = digit_value(c);
        if (n > (max - d) / 10) {
            n = max;
        } else {
            n = n * 10 + d;
        }
    }
    return n;
}

/// The decimal value of a short all-digit field (a day, a month, a year).
inline long long field(std::string_view s) noexcept {
    return number(s);
}

/// The sum of each digit times its weight, over as many digits as both lists have.
inline long long weighted_sum(const std::vector<long long>& digits, const std::vector<long long>& weights) noexcept {
    long long sum = 0;
    for (std::size_t i = 0; i < digits.size() && i < weights.size(); ++i) {
        sum += digits[i] * weights[i];
    }
    return sum;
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

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Only digits (else Characters), exactly thirteen (else Length).
    if (auto e = check_digits(s, {13})) {
        return e;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    const auto d = digits_of(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0) {
        return error_kind::structure;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    const long long county = field(s.substr(7, 2));
    if (!((county >= 1 && county <= 46) || county == 51 || county == 52)) {
        return error_kind::structure;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    const long long month = field(s.substr(3, 2));
    const long long day = field(s.substr(5, 2));
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    long long century = 0;
    switch (d[0]) {
    case 1: case 2: century = 1900; break;
    case 3: case 4: century = 1800; break;
    case 5: case 6: century = 2000; break;
    default: century = 0; break;
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    const bool date_ok = century != 0 ? is_calendar_date(century + field(s.substr(1, 2)), month, day)
                                      : is_month_day(month, day);
    // An impossible date is reported as Date.
    if (!date_ok) {
        return error_kind::date;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    const long long remainder = weighted_sum(d, {2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9}) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    if ((remainder == 10 ? 1 : remainder) == d[12]) {
        return std::nullopt;
    }
    return error_kind::checksum;
}

/// Separators removed; see publicprojects::romania_cod_numeric_personal::compact.
inline std::string compact_unchecked(std::string_view value) {
    return strip_separators(value);
}

}  // namespace detail

/// @brief Validates a Personal Numerical Code (CNP) (Romania).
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

/// @brief The identifier with its separators (space, dot, dash, slash) removed; nothing else is
/// touched.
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

/// @brief A Personal Numerical Code (CNP) (Romania) that has passed validate(), held in its
/// compact() form.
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

}  // namespace romania_cod_numeric_personal
}  // namespace publicprojects

namespace std {

/// @brief Hashes an identifier by its compact form, so it can key an unordered container.
template <>
struct hash<publicprojects::romania_cod_numeric_personal::identifier> {
    /// @brief The hash of the compact form.
    /// @param id the identifier
    /// @return the hash
    std::size_t operator()(const publicprojects::romania_cod_numeric_personal::identifier& id) const noexcept {
        return std::hash<std::string>{}(id.value());
    }
};

}  // namespace std

#endif  // PUBLICPROJECTS_ROMANIA_COD_NUMERIC_PERSONAL_HPP
