// Private helper snippets for the C++ packages, the C++ twins of ../helpers.rs and ../go/helpers.go.
// The generator copies into each header only the snippets its validator uses (and their
// dependencies), inside the header's `detail` namespace, so every package is self-contained and
// shares no code. Format: "// ---- name: dep dep ..." then the snippet. Every snippet is an
// inline function, so the header can be included in many translation units.
//
// std::string_view is a sequence of bytes, as Rust's &str is, so s.size() and s[i] mean exactly
// what Rust's s.len() and s.as_bytes()[i] mean. The character tests below match ASCII bytes only
// and never consult the locale (<cctype> would, and is undefined for negative char values).
// Numbers are `long long`, at least 64 bits, as Go's int; number() saturates like Rust's.

// ---- is_ascii_digit:
/// True when the byte `c` is an ASCII digit.
inline bool is_ascii_digit(char c) noexcept {
    return c >= '0' && c <= '9';
}

// ---- is_ascii_upper:
/// True when the byte `c` is an ASCII upper-case letter.
inline bool is_ascii_upper(char c) noexcept {
    return c >= 'A' && c <= 'Z';
}

// ---- is_ascii_lower:
/// True when the byte `c` is an ASCII lower-case letter.
inline bool is_ascii_lower(char c) noexcept {
    return c >= 'a' && c <= 'z';
}

// ---- digit_value:
/// The value of a byte as a decimal digit: wrapping unsigned `c - '0'`, matching Rust's
/// `wrapping_sub(b'0')` so non-digit bytes never go negative.
inline long long digit_value(char c) noexcept {
    return static_cast<long long>(static_cast<unsigned char>(static_cast<unsigned char>(c) - static_cast<unsigned char>('0')));
}

// ---- strip_separators:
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

// ---- is_digits: is_ascii_digit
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

// ---- is_upper: is_ascii_upper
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

// ---- is_upper_alnum: is_ascii_digit is_ascii_upper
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

// ---- check_digits: is_digits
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

// ---- digits_of: digit_value
/// The value of each byte of an all-digit string.
inline std::vector<long long> digits_of(std::string_view s) {
    std::vector<long long> digits;
    digits.reserve(s.size());
    for (char c : s) {
        digits.push_back(digit_value(c));
    }
    return digits;
}

// ---- number: digit_value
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

// ---- field: number
/// The decimal value of a short all-digit field (a day, a month, a year).
inline long long field(std::string_view s) noexcept {
    return number(s);
}

// ---- weighted_sum:
/// The sum of each digit times its weight, over as many digits as both lists have.
inline long long weighted_sum(const std::vector<long long>& digits, const std::vector<long long>& weights) noexcept {
    long long sum = 0;
    for (std::size_t i = 0; i < digits.size() && i < weights.size(); ++i) {
        sum += digits[i] * weights[i];
    }
    return sum;
}

// ---- modulo: digit_value
/// `digits` (an all-digit string) modulo `n`, digit by digit, so a long number stays exact.
inline long long modulo(std::string_view digits, long long n) noexcept {
    long long r = 0;
    for (char c : digits) {
        r = (r * 10 + digit_value(c)) % n;
    }
    return r;
}

// ---- luhn_valid: is_digits digit_value
/// True when `digits` (check digit last) passes the Luhn check (ISO/IEC 7812-1).
inline bool luhn_valid(std::string_view digits) noexcept {
    if (!is_digits(digits)) {
        return false;
    }
    long long sum = 0;
    for (std::size_t i = 0; i < digits.size(); ++i) {
        long long d = digit_value(digits[digits.size() - 1 - i]);
        if (i % 2 == 1) {
            d *= 2;
            if (d > 9) {
                d -= 9;
            }
        }
        sum += d;
    }
    return sum % 10 == 0;
}

// ---- verhoeff_valid: is_digits
/// True when `digits` (check digit last) passes the Verhoeff check.
inline bool verhoeff_valid(std::string_view digits) noexcept {
    static constexpr unsigned char d[10][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 2, 3, 4, 0, 6, 7, 8, 9, 5},
        {2, 3, 4, 0, 1, 7, 8, 9, 5, 6},
        {3, 4, 0, 1, 2, 8, 9, 5, 6, 7},
        {4, 0, 1, 2, 3, 9, 5, 6, 7, 8},
        {5, 9, 8, 7, 6, 0, 4, 3, 2, 1},
        {6, 5, 9, 8, 7, 1, 0, 4, 3, 2},
        {7, 6, 5, 9, 8, 2, 1, 0, 4, 3},
        {8, 7, 6, 5, 9, 3, 2, 1, 0, 4},
        {9, 8, 7, 6, 5, 4, 3, 2, 1, 0},
    };
    static constexpr unsigned char p[8][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
        {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
        {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
        {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
        {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
        {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
        {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
    };
    if (!is_digits(digits)) {
        return false;
    }
    std::size_t c = 0;
    for (std::size_t i = 0; i < digits.size(); ++i) {
        const auto digit = static_cast<std::size_t>(digits[digits.size() - 1 - i] - '0');
        c = d[c][p[i % 8][digit]];
    }
    return c == 0;
}

// ---- is_calendar_date:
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

// ---- is_month_day: is_calendar_date
/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
inline bool is_month_day(long long month, long long day) noexcept {
    return is_calendar_date(2000, month, day);
}

// ---- char_count:
/// The number of Unicode code points in UTF-8 text, as Rust's `s.chars().count()`: every byte
/// that is not a continuation byte (10xxxxxx) starts a character.
inline std::size_t char_count(std::string_view s) noexcept {
    std::size_t n = 0;
    for (char c : s) {
        if ((static_cast<unsigned char>(c) & 0xC0) != 0x80) {
            ++n;
        }
    }
    return n;
}

// ---- starts_with:
/// True when `s` begins with `prefix` (std::string_view::starts_with is C++20).
inline bool starts_with(std::string_view s, std::string_view prefix) noexcept {
    return s.size() >= prefix.size() && s.substr(0, prefix.size()) == prefix;
}

// ---- one_of:
/// True when `x` equals one of `values`, as Rust's `[..].contains(&x)`.
inline bool one_of(long long x, std::initializer_list<long long> values) noexcept {
    for (long long v : values) {
        if (v == x) {
            return true;
        }
    }
    return false;
}

// ---- one_of_str:
/// True when `s` equals one of `values`, as Rust's `[..].contains(&s)` over strings.
inline bool one_of_str(std::string_view s, std::initializer_list<std::string_view> values) noexcept {
    for (std::string_view v : values) {
        if (v == s) {
            return true;
        }
    }
    return false;
}
