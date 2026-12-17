// ==== costa-rica-cedula-de-identidad
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    E r = check_digits(s, n, (const size_t[]){9, 10}, 2);
    if (r != E_OK) {
        return r;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    if (n == 10) {
        if (s[0] != '0') {
            return E_STRUCTURE;
        }
        s++;
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    if (s[0] == '0') {
        return E_STRUCTURE;
    }
    return E_OK;
}
/* The UTF-8 encodings of the Unicode White_Space characters, which Rust's str trim removes:
 * U+0009 to U+000D, U+0020, U+0085, U+00A0, U+1680, U+2000 to U+200A, U+2028, U+2029, U+202F,
 * U+205F and U+3000. */
static const char *const WHITE_SPACE[] = {
    "\x09", "\x0a", "\x0b", "\x0c", "\x0d", "\x20", "\xc2\x85", "\xc2\xa0", "\xe1\x9a\x80",
    "\xe2\x80\x80", "\xe2\x80\x81", "\xe2\x80\x82", "\xe2\x80\x83", "\xe2\x80\x84", "\xe2\x80\x85",
    "\xe2\x80\x86", "\xe2\x80\x87", "\xe2\x80\x88", "\xe2\x80\x89", "\xe2\x80\x8a", "\xe2\x80\xa8",
    "\xe2\x80\xa9", "\xe2\x80\xaf", "\xe2\x81\x9f", "\xe3\x80\x80",
};
/* The byte length of the white-space character that s (n bytes) starts with when from_end is
 * false, or ends with when it is true; 0 when there is none. */
static size_t white_space_at(const char *s, size_t n, bool from_end) {
    for (size_t k = 0; k < sizeof WHITE_SPACE / sizeof WHITE_SPACE[0]; k++) {
        const char *w = WHITE_SPACE[k];
        size_t len = strlen(w);
        if (len <= n && memcmp(from_end ? s + n - len : s, w, len) == 0) {
            return len;
        }
    }
    return 0;
}
/* Writes the digit string p (len bytes, at most four) left-padded with zeros to four digits at
 * position at of out; returns the next position. */
static size_t emit_padded(const char *p, size_t len, char *out, size_t out_size, size_t at) {
    for (size_t i = len; i < 4; i++) {
        emit(out, out_size, at++, '0');
    }
    for (size_t i = 0; i < len; i++) {
        emit(out, out_size, at++, p[i]);
    }
    return at;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Trim white space as Rust's str trim does (the Unicode White_Space set), from the front
    // and then from the back of what remains.
    const char *t = value;
    size_t tn = length;
    size_t w;
    while ((w = white_space_at(t, tn, false)) > 0) {
        t += w;
        tn -= w;
    }
    while ((w = white_space_at(t, tn, true)) > 0) {
        tn -= w;
    }
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    // Only three parts can match, so the first three are kept and the rest are just counted.
    const char *part[3] = {t, t, t};
    size_t part_len[3] = {0, 0, 0};
    size_t parts = 1;
    size_t from = 0;
    for (size_t i = 0; i <= tn; i++) {
        if (i == tn || t[i] == '-') {
            if (parts <= 3) {
                part[parts - 1] = t + from;
                part_len[parts - 1] = i - from;
            }
            if (i < tn) {
                parts++;
            }
            from = i + 1;
        }
    }
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts == 3 && is_digits(part[0], part_len[0]) && is_digits(part[1], part_len[1]) &&
        is_digits(part[2], part_len[2]) && part_len[0] == 1 && part_len[1] <= 4 && part_len[2] <= 4) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        size_t at = 0;
        emit(out, out_size, at++, part[0][0]);
        at = emit_padded(part[1], part_len[1], out, out_size, at);
        at = emit_padded(part[2], part_len[2], out, out_size, at);
        return at;
    }
    // Any other written form: just remove separators and let validate_compact judge it.
    return strip_separators(value, length, out, out_size);
}
// TESTS
static void test_reads_the_dashed_form(void) {
    // The dashed form with short parts is zero-padded to nine digits.
    expect_compact("1-613-584", "106130584");
    // That padded form is then accepted.
    expect("1-613-584", E_OK);
    // Unicode White_Space is trimmed; U+001C and overlong UTF-8 are not.
    expect_compact("\302\240" "1-613-584\343\200\200", "106130584");
    expect("\302\240" "1-613-584\343\200\200", E_OK);
    expect("\034" "1-613-584", E_CHARACTERS);
    expect("\300\240" "1-613-584", E_CHARACTERS);
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", E_OK);
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("10613058", E_LENGTH);
}
