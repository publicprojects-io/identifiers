// Private helper snippets for the C packages, the C twins of ../helpers.rs (and of the Go, Java,
// C# and TypeScript helpers). The generator copies into each package only the snippets its
// validator uses (and their dependencies), so every package is self-contained and shares no code.
// Format: "// ---- name: dep dep ..." then the snippet.
//
// C strings are bytes, exactly like Rust's &str: a string is passed as a pointer and a byte
// length (s, n), so n means what Rust's s.len() means and s[i] what s.as_bytes()[i] means, and
// a slice &s[a..b] is (s + a, b - a). The character tests below match ASCII bytes only. Every
// helper is `static`: nothing here is visible outside the package's own source file. `E` and
// `E_...` are replaced by the package's result type and constants when the package is generated.

// ---- emit:
/* Writes byte c at position at of a compact form being built in out (out_size bytes), when it
 * fits with room left for the terminating NUL; otherwise does nothing. Every compact function
 * writes through emit, so a short buffer is never overrun, and returns the full length. */
static void emit(char *out, size_t out_size, size_t at, char c) {
    if (out != NULL && at + 1 < out_size) {
        out[at] = c;
    }
}

// ---- strip_separators: emit
/* The identifier (length bytes) with its separators (space, dot, dash, slash) removed; nothing
 * else is touched. Writes what fits into out (see emit) and returns the full length. */
static size_t strip_separators(const char *value, size_t length, char *out, size_t out_size) {
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}

// ---- is_digit:
/* True when byte c is an ASCII digit. */
static bool is_digit(char c) {
    return c >= '0' && c <= '9';
}

// ---- is_upper_letter:
/* True when byte c is an ASCII upper-case letter. */
static bool is_upper_letter(char c) {
    return c >= 'A' && c <= 'Z';
}

// ---- is_digits: is_digit
/* True when s (n bytes) is non-empty and every byte is an ASCII digit. */
static bool is_digits(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i])) {
            return false;
        }
    }
    return true;
}

// ---- is_upper: is_upper_letter
/* True when s (n bytes) is non-empty and every byte is an ASCII upper-case letter. */
static bool is_upper(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_upper_letter(s[i])) {
            return false;
        }
    }
    return true;
}

// ---- is_upper_alnum: is_digit is_upper_letter
/* True when s (n bytes) is non-empty and every byte is an ASCII digit or upper-case letter. */
static bool is_upper_alnum(const char *s, size_t n) {
    if (n == 0) {
        return false;
    }
    for (size_t i = 0; i < n; i++) {
        if (!is_digit(s[i]) && !is_upper_letter(s[i])) {
            return false;
        }
    }
    return true;
}

// ---- is_ascii:
/* True when every byte of s (n bytes) is ASCII (Rust's str::is_ascii; true when empty). */
static bool is_ascii(const char *s, size_t n) {
    for (size_t i = 0; i < n; i++) {
        if ((unsigned char)s[i] >= 0x80) {
            return false;
        }
    }
    return true;
}

// ---- char_count:
/* The number of characters (Unicode code points) of the UTF-8 string s (n bytes), as Rust's
 * s.chars().count(): every byte that is not a continuation byte (10xxxxxx) starts one. */
static size_t char_count(const char *s, size_t n) {
    size_t count = 0;
    for (size_t i = 0; i < n; i++) {
        if (((unsigned char)s[i] & 0xC0) != 0x80) {
            count++;
        }
    }
    return count;
}

// ---- byte_in:
/* True when byte c is one of the bytes of the NUL-terminated set (Rust's b"...".contains(&c)).
 * The NUL byte itself is never in the set. */
static bool byte_in(char c, const char *set) {
    for (size_t i = 0; set[i] != '\0'; i++) {
        if (set[i] == c) {
            return true;
        }
    }
    return false;
}

// ---- starts_with:
/* True when s (n bytes) begins with the NUL-terminated prefix (Rust's s.starts_with(prefix)). */
static bool starts_with(const char *s, size_t n, const char *prefix) {
    size_t i = 0;
    for (; prefix[i] != '\0'; i++) {
        if (i >= n || s[i] != prefix[i]) {
            return false;
        }
    }
    return true;
}

// ---- equals:
/* True when s (n bytes) is exactly the NUL-terminated text (Rust's s == "text"). */
static bool equals(const char *s, size_t n, const char *text) {
    size_t i = 0;
    for (; text[i] != '\0'; i++) {
        if (i >= n || s[i] != text[i]) {
            return false;
        }
    }
    return i == n;
}

// ---- check_digits: is_digits
/* Every byte a digit (else Characters), and the length one of the count allowed lengths (else
 * Length); E_OK when both hold. */
static E check_digits(const char *s, size_t n, const size_t *lengths, size_t count) {
    if (!is_digits(s, n)) {
        return E_CHARACTERS;
    }
    for (size_t i = 0; i < count; i++) {
        if (lengths[i] == n) {
            return E_OK;
        }
    }
    return E_LENGTH;
}

// ---- digits_of:
/* The value of each byte of an all-digit string s (n bytes), written to d (n entries). */
static void digits_of(const char *s, size_t n, uint32_t *d) {
    for (size_t i = 0; i < n; i++) {
        d[i] = (uint32_t)(unsigned char)((unsigned char)s[i] - '0');
    }
}

// ---- number:
/* The decimal value of an all-digit string s (n bytes); long input saturates. */
static uint64_t number(const char *s, size_t n) {
    uint64_t value = 0;
    for (size_t i = 0; i < n; i++) {
        uint64_t d = (uint64_t)(unsigned char)((unsigned char)s[i] - '0');
        if (value > (UINT64_MAX - d) / 10) {
            value = UINT64_MAX;
        } else {
            value = value * 10 + d;
        }
    }
    return value;
}

// ---- field: number
/* The decimal value of a short all-digit field (a day, a month, a year); saturates at
 * UINT32_MAX. */
static uint32_t field(const char *s, size_t n) {
    uint64_t value = number(s, n);
    return value > UINT32_MAX ? UINT32_MAX : (uint32_t)value;
}

// ---- weighted_sum:
/* The sum of each digit times its weight, over as many digits as both arrays have (nd digits,
 * nw weights). Unsigned 32-bit arithmetic, as Rust's u32. */
static uint32_t weighted_sum(const uint32_t *d, size_t nd, const uint32_t *w, size_t nw) {
    uint32_t sum = 0;
    for (size_t i = 0; i < nd && i < nw; i++) {
        sum += d[i] * w[i];
    }
    return sum;
}

// ---- modulo:
/* digits (an all-digit string of n bytes) modulo m, digit by digit, so a long number needs no
 * big integers. */
static uint32_t modulo(const char *digits, size_t n, uint32_t m) {
    uint32_t r = 0;
    for (size_t i = 0; i < n; i++) {
        r = (r * 10 + (uint32_t)(unsigned char)((unsigned char)digits[i] - '0')) % m;
    }
    return r;
}

// ---- luhn_valid: is_digits
/* True when digits (n bytes, check digit last) passes the Luhn check (ISO/IEC 7812-1). */
static bool luhn_valid(const char *digits, size_t n) {
    if (!is_digits(digits, n)) {
        return false;
    }
    uint32_t sum = 0;
    for (size_t i = 0; i < n; i++) {
        uint32_t d = (uint32_t)(digits[n - 1 - i] - '0');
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
/* True when digits (n bytes, check digit last) passes the Verhoeff check. */
static bool verhoeff_valid(const char *digits, size_t n) {
    static const unsigned char D[10][10] = {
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
    static const unsigned char P[8][10] = {
        {0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
        {1, 5, 7, 6, 2, 8, 3, 0, 9, 4},
        {5, 8, 0, 3, 7, 9, 6, 1, 4, 2},
        {8, 9, 1, 6, 0, 4, 3, 5, 2, 7},
        {9, 4, 5, 3, 1, 2, 6, 8, 7, 0},
        {4, 2, 8, 6, 5, 7, 3, 9, 0, 1},
        {2, 7, 9, 3, 8, 0, 6, 4, 1, 5},
        {7, 0, 4, 6, 9, 1, 3, 2, 5, 8},
    };
    if (!is_digits(digits, n)) {
        return false;
    }
    unsigned c = 0;
    for (size_t i = 0; i < n; i++) {
        c = D[c][P[i % 8][digits[n - 1 - i] - '0']];
    }
    return c == 0;
}

// ---- is_calendar_date:
/* True when year, month (1 to 12) and day name a real calendar day; the year is a full year. */
static bool is_calendar_date(uint32_t year, uint32_t month, uint32_t day) {
    bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    uint32_t last;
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
/* True when month and day could be a real day in some year: February allows 29, because the
 * century of a two-digit year is not always known. */
static bool is_month_day(uint32_t month, uint32_t day) {
    return is_calendar_date(2000, month, day);
}
