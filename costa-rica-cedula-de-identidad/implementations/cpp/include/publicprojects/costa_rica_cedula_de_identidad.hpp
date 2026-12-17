/// @file
/// @brief Validate the Identity Card Number of Costa Rica (Cédula de Identidad (Cédula de Persona
/// Física)).
///
/// A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
/// digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
/// leading zeroes padded. It has no check digit, so only the parts and their lengths can be
/// checked.
///
/// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
/// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
/// leading zero) are required. There is no check digit.
///
/// The rules are tried in order and the first one broken is reported:
///
///  - error_kind::characters: a character outside the identifier's alphabet, such as a letter where
///    only digits belong, a lower-case letter, or a symbol.
///  - error_kind::length: too few or too many characters once separators are removed.
///  - error_kind::structure: a rule of the scheme is broken, such as an unassigned prefix, a
///    reserved block, a region code that does not exist, or a serial that is never issued.
///
/// Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
/// that passes is well formed; it does not prove that the identifier was issued.
///
/// This header is the C++ twin of the Rust crate costa-rica-cedula-de-identidad: same rules, same
/// error kinds, same worked examples. The contract is in spec/index.md. It needs C++17 and nothing
/// beyond the standard library.
///
/// @code
/// namespace id = publicprojects::costa_rica_cedula_de_identidad;
/// id::validate("1-0613-0584");                    // std::nullopt
/// id::identifier::parse("1-0613-0584").value();   // "106130584"
/// @endcode

#ifndef PUBLICPROJECTS_COSTA_RICA_CEDULA_DE_IDENTIDAD_HPP
#define PUBLICPROJECTS_COSTA_RICA_CEDULA_DE_IDENTIDAD_HPP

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

/// @brief The Identity Card Number (Costa Rica): validate, compact and parse.
namespace costa_rica_cedula_de_identidad {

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

    /// Checksum: The check digit or check letter does not match. Never reported by this identifier;
    /// it exists so that every identifier package has the same error kinds.
    checksum,

    /// Date: An embedded date of birth that is not a real calendar date. Never reported by this
    /// identifier; it exists so that every identifier package has the same error kinds.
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

inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if (auto e = check_digits(s, {9, 10})) {
        return e;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if (s.size() == 10) {
        if (s[0] != '0') {
            return error_kind::structure;
        }
        s = s.substr(1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if (s[0] == '0') {
        return error_kind::structure;
    }
    return std::nullopt;
}

/// True when the code point is in the Unicode White_Space set, which is what Rust's str trim
/// removes.
inline bool is_rust_white_space(std::uint32_t c) noexcept {
    return (c >= 0x09 && c <= 0x0D) || c == 0x20 || c == 0x85 || c == 0xA0 || c == 0x1680
        || (c >= 0x2000 && c <= 0x200A) || c == 0x2028 || c == 0x2029 || c == 0x202F || c == 0x205F
        || c == 0x3000;
}

/// The code point of the UTF-8 character that starts at byte `i` and its length in bytes. A
/// byte that does not start a well-formed character counts as one character that is not white
/// space (input from Rust is always UTF-8, so this only keeps other input safe).
inline std::pair<std::uint32_t, std::size_t> decode_at(std::string_view s, std::size_t i) noexcept {
    const auto b = static_cast<unsigned char>(s[i]);
    std::size_t n = 0;
    std::uint32_t c = 0;
    if (b < 0x80) {
        return {b, 1};
    } else if ((b & 0xE0) == 0xC0) {
        n = 2;
        c = b & 0x1Fu;
    } else if ((b & 0xF0) == 0xE0) {
        n = 3;
        c = b & 0x0Fu;
    } else if ((b & 0xF8) == 0xF0) {
        n = 4;
        c = b & 0x07u;
    } else {
        return {0xFFFD, 1};
    }
    if (i + n > s.size()) {
        return {0xFFFD, 1};
    }
    for (std::size_t k = 1; k < n; ++k) {
        const auto next = static_cast<unsigned char>(s[i + k]);
        if ((next & 0xC0) != 0x80) {
            return {0xFFFD, 1};
        }
        c = (c << 6) | (next & 0x3Fu);
    }
    if ((n == 2 && c < 0x80) || (n == 3 && (c < 0x800 || (c >= 0xD800 && c <= 0xDFFF)))
        || (n == 4 && (c < 0x10000 || c > 0x10FFFF))) {
        return {0xFFFD, 1};
    }
    return {c, n};
}

/// The value with leading and trailing Unicode white space removed, as Rust's str trim.
inline std::string_view rust_trim(std::string_view value) noexcept {
    // Walk forwards over the characters; start is the first byte of the first non-space
    // character and end is just past the last one.
    std::size_t start = value.size();
    std::size_t end = 0;
    for (std::size_t i = 0; i < value.size();) {
        const auto [c, n] = decode_at(value, i);
        if (!is_rust_white_space(c)) {
            if (start == value.size()) {
                start = i;
            }
            end = i + n;
        }
        i += n;
    }
    return start < end ? value.substr(start, end - start) : std::string_view();
}

inline std::string compact_unchecked(std::string_view value) {
    // Trim white space as Rust's str trim does (the Unicode White_Space set), then split the
    // written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    const std::string_view trimmed = rust_trim(value);
    std::vector<std::string_view> parts;
    std::size_t from = 0;
    for (std::size_t i = 0; i < trimmed.size(); ++i) {
        if (trimmed[i] == '-') {
            parts.push_back(trimmed.substr(from, i - from));
            from = i + 1;
        }
    }
    parts.push_back(trimmed.substr(from));
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts.size() == 3 && is_digits(parts[0]) && is_digits(parts[1]) && is_digits(parts[2]) && parts[0].size() == 1
        && parts[1].size() <= 4 && parts[2].size() <= 4) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        std::string out(parts[0]);
        out.append(4 - parts[1].size(), '0').append(parts[1]);
        out.append(4 - parts[2].size(), '0').append(parts[2]);
        return out;
    }
    // Any other written form: just remove separators and let validate_compact judge it.
    return strip_separators(value);
}

}  // namespace detail

/// @brief Validates a Identity Card Number (Costa Rica).
///
/// The value is first reduced to its compact() form; the rules then run in order and the first
/// one broken is returned. The errors this identifier can report, in that order:
///
///  - error_kind::characters: a character outside the identifier's alphabet, such as a letter where
///    only digits belong, a lower-case letter, or a symbol.
///  - error_kind::length: too few or too many characters once separators are removed.
///  - error_kind::structure: a rule of the scheme is broken, such as an unassigned prefix, a
///    reserved block, a region code that does not exist, or a serial that is never issued.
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

/// @brief The identifier as the validator reads it: separators removed (keeps nothing but digits;
/// the written form P-TTTT-AAAA is checked part by part); nothing else is touched.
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

/// @brief A Identity Card Number (Costa Rica) that has passed validate(), held in its compact()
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

}  // namespace costa_rica_cedula_de_identidad
}  // namespace publicprojects

namespace std {

/// @brief Hashes an identifier by its compact form, so it can key an unordered container.
template <>
struct hash<publicprojects::costa_rica_cedula_de_identidad::identifier> {
    /// @brief The hash of the compact form.
    /// @param id the identifier
    /// @return the hash
    std::size_t operator()(const publicprojects::costa_rica_cedula_de_identidad::identifier& id) const noexcept {
        return std::hash<std::string>{}(id.value());
    }
};

}  // namespace std

#endif  // PUBLICPROJECTS_COSTA_RICA_CEDULA_DE_IDENTIDAD_HPP
