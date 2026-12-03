// ==== canada-social-insurance-number
static E validate_compact(const char *s, size_t n) {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_luhn_digit(void) {
    expect("046 454 286", E_OK);
    expect("046 454 287", E_CHECKSUM);
}

// ==== australia-tax-file-number
static E validate_compact(const char *s, size_t n) {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    uint32_t d[9];
    digits_of(s, n, d);
    if (weighted_sum(d, 9, (const uint32_t[]){1, 4, 3, 7, 5, 8, 6, 9, 10}, 9) % 11 == 0) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_nine_digit_weights(void) {
    expect("123 456 782", E_OK);
    expect("123 456 78", E_LENGTH);
    expect("123 456 783", E_CHECKSUM);
}

// ==== bharat-aadhaar
static E validate_compact(const char *s, size_t n) {
    // An Aadhaar number is always twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s[0] == '0' || s[0] == '1') {
        return E_STRUCTURE;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeff_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_rejects_a_leading_one_and_a_wrong_check(void) {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", E_STRUCTURE);
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", E_CHECKSUM);
}

// ==== chile-rol-unico-nacional
static E validate_compact(const char *s, size_t n) {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    bool shape = n > 0;
    for (size_t i = 0; shape && i + 1 < n; i++) {
        shape = is_digit(s[i]);
    }
    shape = shape && (is_digit(s[n - 1]) || s[n - 1] == 'K');
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape) {
        return E_CHARACTERS;
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (n < 2 || n > 9) {
        return E_LENGTH;
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    uint32_t sum = 0;
    for (size_t i = 0; i + 1 < n; i++) {
        uint32_t digit = (uint32_t)(s[n - 2 - i] - '0');
        sum += digit * (2 + (uint32_t)(i % 6));
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    uint32_t value = 11 - sum % 11;
    char expected;
    if (value == 11) {
        expected = '0';
    } else if (value == 10) {
        expected = 'K';
    } else {
        expected = (char)('0' + value);
    }
    // The computed character must equal the last character as given, else Checksum.
    return expected == s[n - 1] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_short_body_and_k_or_zero_check(void) {
    expect("1-9", E_OK);
    expect("100008-K", E_OK);
    expect("100002-0", E_OK);
    expect("100008-k", E_CHARACTERS);
    expect("12.345.678-0", E_CHECKSUM);
}

// ==== uruguay-cedula-de-identidad
static E validate_compact(const char *s, size_t n) {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    E r = check_digits(s, n, (const size_t[]){7, 8}, 2);
    if (r != E_OK) {
        return r;
    }
    // The body is everything but the last (check) digit.
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    uint32_t body[7] = {0};
    size_t pad = 7 - (n - 1);
    digits_of(s, n - 1, body + pad);
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    uint32_t check = (10 - weighted_sum(body, 7, (const uint32_t[]){2, 9, 8, 7, 6, 3, 4}, 7) % 10) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    return (uint64_t)check == number(s + n - 1, 1) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_six_and_seven_digit_bodies(void) {
    expect("1.234.567-2", E_OK);
    expect("123.456-1", E_OK);
    expect("123.456-2", E_CHECKSUM);
}

// ==== ecuador-cedula-de-identidad
static E validate_compact(const char *s, size_t n) {
    // A cédula is exactly ten digits.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[10];
    digits_of(s, n, d);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    uint32_t province = field(s, 2);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5) {
        return E_STRUCTURE;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    uint32_t sum = 0;
    for (size_t i = 0; i < 9; i++) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        uint32_t product = d[i] * (i % 2 == 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - sum % 10) % 10 == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_province_abroad_and_person_digit(void) {
    expect("1710034065", E_OK);
    expect("3010034068", E_OK);
    expect("2510034065", E_STRUCTURE);
    expect("1760034065", E_STRUCTURE);
    expect("1710034066", E_CHECKSUM);
}

// ==== argentina-codigo-unico-de-identificacion-laboral
static E validate_compact(const char *s, size_t n) {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!(equals(s, 2, "20") || equals(s, 2, "23") || equals(s, 2, "24") || equals(s, 2, "27")
          || equals(s, 2, "30") || equals(s, 2, "33") || equals(s, 2, "34"))) {
        return E_STRUCTURE;
    }
    uint32_t d[11];
    digits_of(s, n, d);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    uint32_t check = 11 - weighted_sum(d, 11, (const uint32_t[]){5, 4, 3, 2, 7, 6, 5, 4, 3, 2}, 10) % 11;
    if (check == 11) {
        check = 0;
    }
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("2012345678", E_LENGTH);
    expect("00123456786", E_STRUCTURE);
    expect("30123456786", E_CHECKSUM);
}

// ==== mexico-clave-unica-de-registro-de-poblacion
// Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
// 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
static uint32_t curp_value(char c) {
    if (is_digit(c)) {
        return (uint32_t)(c - '0');
    }
    if (c >= 'A' && c <= 'N') {
        return (uint32_t)(c - 'A') + 10;
    }
    return (uint32_t)(c - 'A') + 11;
}
static E validate_compact(const char *s, size_t n) {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if (n == 0) {
        return E_CHARACTERS;
    }
    for (size_t i = 0; i < n; i++) {
        if (is_digit(s[i]) || is_upper_letter(s[i])) {
            continue;
        }
        // Ñ is U+00D1, the two bytes C3 91 in UTF-8.
        if ((unsigned char)s[i] == 0xC3 && i + 1 < n && (unsigned char)s[i + 1] == 0x91) {
            i++;
            continue;
        }
        return E_CHARACTERS;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (char_count(s, n) != 18) {
        return E_LENGTH;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes byte indexing safe.
    if (!is_ascii(s, n)) {
        return E_STRUCTURE;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    bool shape = is_upper(s, 4)
        && is_digits(s + 4, 6)
        && (s[10] == 'H' || s[10] == 'M' || s[10] == 'X')
        && is_upper(s + 11, 5)
        && is_upper_alnum(s + 16, 1)
        && is_digit(s[17]);
    // A character of the right kind in the wrong place is Structure.
    if (!shape) {
        return E_STRUCTURE;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!is_month_day(field(s + 6, 2), field(s + 8, 2))) {
        return E_DATE;
    }
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    uint32_t sum = 0;
    for (size_t i = 0; i < 17; i++) {
        sum += curp_value(s[i]) * (uint32_t)(18 - i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - sum % 10) % 10 == (uint32_t)(s[17] - '0') ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // A CURP has no separators to strip, so the value is used exactly as given.
    for (size_t i = 0; i < length; i++) {
        emit(out, out_size, i, value[i]);
    }
    return length;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("GODE561231HDFRRN0", E_LENGTH);
    expect("0ODE561231HDFRRN00", E_STRUCTURE);
    expect("GODE560231HDFRRN00", E_DATE);
    expect("AODE561231HDFRRN00", E_CHECKSUM);
}

static void test_checks_sex_letter_and_enye(void) {
    expect("GODE560229XDFRRN04", E_OK);
    expect("GODE561231\303\221DFRRN00", E_STRUCTURE);
    expect("GODE561231ZDFRRN00", E_STRUCTURE);
}

// ==== south-africa-identity-number
static E validate_compact(const char *s, size_t n) {
    // A South African ID number is thirteen digits.
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!is_month_day(field(s + 2, 2), field(s + 4, 2))) {
        return E_DATE;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' && s[10] != '1') {
        return E_STRUCTURE;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("8001015009287", E_STRUCTURE);
}

// ==== singapore-national-registration-identity-card
static E validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (n != 9) {
        return E_LENGTH;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (!(s[0] == 'S' || s[0] == 'T' || s[0] == 'F' || s[0] == 'G') || !is_digits(s + 1, 7)
        || !is_upper_letter(s[8])) {
        return E_STRUCTURE;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    uint32_t offset = (s[0] == 'T' || s[0] == 'G') ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    uint32_t d[7];
    digits_of(s + 1, 7, d);
    uint32_t sum = weighted_sum(d, 7, (const uint32_t[]){2, 7, 6, 5, 4, 3, 2}, 7) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    const char *table = (s[0] == 'S' || s[0] == 'T') ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == s[8] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("S1234567", E_LENGTH);
    expect("01234567D", E_STRUCTURE);
    expect("F1234567D", E_CHECKSUM);
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
static E validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // One letter and nine digits: ten characters.
    if (n != 10) {
        return E_LENGTH;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (!is_upper_letter(s[0]) || !(s[1] == '1' || s[1] == '2' || s[1] == '8' || s[1] == '9')
        || !is_digits(s + 1, n - 1)) {
        return E_STRUCTURE;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const char *letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    uint32_t position = 0;
    for (uint32_t i = 0; letters[i] != '\0'; i++) {
        if (letters[i] == s[0]) {
            position = i;
            break;
        }
    }
    uint32_t code = position + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    uint32_t d[9];
    digits_of(s + 1, n - 1, d);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    uint32_t sum = code / 10 + code % 10 * 9 + weighted_sum(d, 9, (const uint32_t[]){8, 7, 6, 5, 4, 3, 2, 1}, 8) + d[8];
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0123456789", E_STRUCTURE);
    expect("B123456789", E_CHECKSUM);
}

// ==== nihon-kojin-bango
static E validate_compact(const char *s, size_t n) {
    // An Individual Number (My Number) is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    static const uint32_t weights[11] = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    uint32_t sum = 0;
    for (size_t i = 0; i < 11; i++) {
        sum += (uint32_t)(s[10 - i] - '0') * weights[i];
    }
    uint32_t remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    uint32_t check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return (uint64_t)check == number(s + 11, 1) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_remainders_zero_and_one(void) {
    expect("1234 5678 9018", E_OK);
    expect("100000000080", E_OK);
    expect("100000000030", E_OK);
    expect("1234 5678 9019", E_CHECKSUM);
}

// ==== zhongguo-jumin-shenfenzheng-haoma
static E validate_compact(const char *s, size_t n) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    bool shape = n > 0;
    for (size_t i = 0; shape && i + 1 < n; i++) {
        shape = is_digit(s[i]);
    }
    shape = shape && (is_digit(s[n - 1]) || s[n - 1] == 'X');
    if (!shape) {
        return E_CHARACTERS;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (n != 18) {
        return E_LENGTH;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!is_calendar_date(field(s + 6, 4), field(s + 10, 2), field(s + 12, 2))) {
        return E_DATE;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    static const uint32_t weights[17] = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
    // The weighted sum modulo 11 selects the check character.
    uint32_t d[17];
    digits_of(s, 17, d);
    uint32_t index = weighted_sum(d, 17, weights, 17) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432"[index] == s[17] ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // The number has no separators to strip, so the value is used exactly as given.
    for (size_t i = 0; i < length; i++) {
        emit(out, out_size, i, value[i]);
    }
    return length;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("01010519491231002X", E_CHECKSUM);
}

static void test_checks_check_x_and_leap_years(void) {
    expect("11010519491231002X", E_OK);
    expect("110105200002290021", E_OK);
    expect("11010519000229002X", E_DATE);
    expect("11010519491231002x", E_CHARACTERS);
    expect("110105491231002", E_LENGTH);
}

// ==== yisrael-teudat-zehut
static E validate_compact(const char *s, size_t n) {
    // The full nine-digit form, including leading zeros, is required.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    uint32_t d[9];
    digits_of(s, n, d);
    uint32_t total = 0;
    for (size_t i = 0; i < 9; i++) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        uint32_t product = d[i] * (i % 2 == 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_nine_digits_and_luhn(void) {
    expect("000000018", E_OK);
    expect("18", E_LENGTH);
    expect("000000019", E_CHECKSUM);
}

// ==== iran-kod-e-melli
static E validate_compact(const char *s, size_t n) {
    // A national code is ten digits (the first three identify the issuing office).
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    bool same = true;
    for (size_t i = 1; i < n; i++) {
        if (s[i] != s[0]) {
            same = false;
            break;
        }
    }
    if (same) {
        return E_STRUCTURE;
    }
    uint32_t d[10];
    digits_of(s, n, d);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    uint32_t remainder = weighted_sum(d, 10, (const uint32_t[]){10, 9, 8, 7, 6, 5, 4, 3, 2}, 9) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    uint32_t check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_repeated_digits_and_low_remainders(void) {
    expect("0499370899", E_OK);
    expect("0499370090", E_OK);
    expect("0499370041", E_OK);
    expect("1111111111", E_STRUCTURE);
    expect("0499370890", E_CHECKSUM);
}

// ==== al-imarat-raqm-al-huwiyah
static E validate_compact(const char *s, size_t n) {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    E r = check_digits(s, n, (const size_t[]){15}, 1);
    if (r != E_OK) {
        return r;
    }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!starts_with(s, n, "784")) {
        return E_STRUCTURE;
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("084198012345678", E_STRUCTURE);
    expect("784098012345678", E_CHECKSUM);
}

// ==== hong-kong-identity-card
// Letter values: A is 10 through Z at 35.
static uint32_t letter(char c) {
    return (uint32_t)(c - 'A') + 10;
}
static E validate_compact(const char *s, size_t n) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The number of leading letters: one for most cards, two for some later series.
    size_t letters = 0;
    while (letters < n && is_upper_letter(s[letters])) {
        letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    bool shape = letters >= 1 && letters <= 2
        && n == letters + 7
        && is_digits(s + letters, 6)
        && (is_digit(s[n - 1]) || s[n - 1] == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        return n >= 8 && n <= 9 ? E_STRUCTURE : E_LENGTH;
    }
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    uint32_t values[8];
    values[0] = letters == 1 ? 36 : letter(s[0]);
    values[1] = letter(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    digits_of(s + letters, 6, values + 2);
    // The eight values are weighted 9 down to 2 from the left.
    uint32_t sum = weighted_sum(values, 8, (const uint32_t[]){9, 8, 7, 6, 5, 4, 3, 2}, 8);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    uint32_t value = 11 - sum % 11;
    char expected;
    if (value == 11) {
        expected = '0';
    } else if (value == 10) {
        expected = 'A';
    } else {
        expected = (char)('0' + value);
    }
    // The computed character must equal the last character, else Checksum.
    return expected == s[n - 1] ? E_OK : E_CHECKSUM;
}
static size_t compact_unchecked(const char *value, size_t length, char *out, size_t out_size) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    size_t len = 0;
    for (size_t i = 0; i < length; i++) {
        char c = value[i];
        if (c != ' ' && c != '.' && c != '-' && c != '/' && c != '(' && c != ')') {
            emit(out, out_size, len++, c);
        }
    }
    return len;
}
// TESTS
static void test_checks_one_and_two_letter_prefixes(void) {
    expect("A123456(3)", E_OK);
    expect("AB123402(A)", E_OK);
    expect("A123404(0)", E_OK);
    expect("ABC12345(6)", E_STRUCTURE);
    expect("A123456(B)", E_STRUCTURE);
    expect("A123456(4)", E_CHECKSUM);
}

// ==== prathet-thai-lek-prajam-tua-prachachon
static E validate_compact(const char *s, size_t n) {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[13];
    digits_of(s, n, d);
    // The first twelve digits are weighted 13 down to 2 from the left.
    uint32_t sum = weighted_sum(d, 13, (const uint32_t[]){13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2}, 12);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - sum % 11) % 10 == d[12] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0101700203514", E_CHECKSUM);
}

// ==== australia-individual-healthcare-identifier
static E validate_compact(const char *s, size_t n) {
    // An IHI is sixteen digits, in the same format as a card number.
    E r = check_digits(s, n, (const size_t[]){16}, 1);
    if (r != E_OK) {
        return r;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!starts_with(s, n, "800360")) {
        return E_STRUCTURE;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("800360876543210", E_LENGTH);
    expect("0003608765432109", E_STRUCTURE);
    expect("8003600765432109", E_CHECKSUM);
}

// ==== united-states-social-security-number
static E validate_compact(const char *s, size_t n) {
    // An SSN is nine digits.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-3 are the area number.
    uint32_t area = field(s, 3);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || equals(s + 3, 2, "00") || equals(s + 5, n - 5, "0000")) {
        return E_STRUCTURE;
    }
    return E_OK;
}
// TESTS
static void test_checks_excluded_area_group_and_serial(void) {
    expect("123-45-6789", E_OK);
    expect("000-45-6789", E_STRUCTURE);
    expect("666-45-6789", E_STRUCTURE);
    expect("900-45-6789", E_STRUCTURE);
    expect("123-00-6789", E_STRUCTURE);
    expect("123-45-0000", E_STRUCTURE);
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
static E validate_compact(const char *s, size_t n) {
    // An IIN is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[12];
    digits_of(s, n, d);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6) {
        return E_STRUCTURE;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    uint32_t century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!is_calendar_date(century + field(s, 2), field(s + 2, 2), field(s + 4, 2))) {
        return E_DATE;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    uint32_t check = weighted_sum(d, 12, (const uint32_t[]){1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}, 11) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = weighted_sum(d, 12, (const uint32_t[]){3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2}, 11) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("050101300016", E_CHECKSUM);
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
static E validate_compact(const char *s, size_t n) {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // Signed integers, because the first weight is negative.
    static const int64_t weights[9] = {-1, 5, 7, 9, 4, 6, 10, 5, 7};
    int64_t d[10];
    for (size_t i = 0; i < 10; i++) {
        d[i] = (int64_t)(s[i] - '0');
    }
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (zip stops after nine weights).
    int64_t sum = 0;
    for (size_t i = 0; i < 9; i++) {
        sum += d[i] * weights[i];
    }
    // rem_euclid keeps the remainder in 0 to 10 even for a negative sum; then modulo 10 turns
    // 10 into 0. The result must equal the tenth digit, else Checksum.
    return ((sum % 11) + 11) % 11 % 10 == d[9] ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("300632185", E_LENGTH);
    expect("0006321856", E_CHECKSUM);
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
static E validate_compact(const char *s, size_t n) {
    // Both the national ID and the iqama are ten digits.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (s[0] != '1' && s[0] != '2') {
        return E_STRUCTURE;
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0000000008", E_STRUCTURE);
    expect("2000000008", E_CHECKSUM);
}

// ==== malaysia-kad-pengenalan
static E validate_compact(const char *s, size_t n) {
    // A MyKad number is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return is_month_day(field(s + 2, 2), field(s + 4, 2)) ? E_OK : E_DATE;
}
// TESTS
static void test_checks_month_day_and_leap_day(void) {
    expect("800101-14-5678", E_OK);
    expect("990229-14-5678", E_OK);
    expect("800230-14-5678", E_DATE);
}

// ==== indonesia-nomor-induk-kependudukan
static E validate_compact(const char *s, size_t n) {
    // A NIK is sixteen digits.
    E r = check_digits(s, n, (const size_t[]){16}, 1);
    if (r != E_OK) {
        return r;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (starts_with(s, n, "00")) {
        return E_STRUCTURE;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    uint32_t day = field(s + 6, 2);
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return is_month_day(field(s + 8, 2), day) ? E_OK : E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0071014501800001", E_STRUCTURE);
}
