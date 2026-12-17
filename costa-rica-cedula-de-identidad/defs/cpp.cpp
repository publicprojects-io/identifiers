// ==== costa-rica-cedula-de-identidad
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
// TESTS
void test_reads_the_dashed_form() {
    // The dashed form with short parts is zero-padded to nine digits.
    CHECK(compact("1-613-584") == "106130584");
    // That padded form is then accepted.
    expect("1-613-584", std::nullopt);
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", std::nullopt);
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", error_kind::structure);
    // Overlong UTF-8 sequences and ASCII controls are not White_Space and are rejected.
    expect("\xc0\xa0" "1-613-584", error_kind::characters);
    expect("\xe0\x80\xa0" "1-613-584", error_kind::characters);
    expect("\xf0\x80\x80\xa0" "1-613-584", error_kind::characters);
    expect("\x1c" "1-613-584", error_kind::characters);
}

void test_covers_worked_cases() {
    expect("10613058", error_kind::length);
}
