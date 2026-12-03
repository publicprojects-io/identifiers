// ==== aotearoa-national-health-index
// The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
// A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
static const char LETTERS[] = "ABCDEFGHJKLMNPQRSTUVWXYZ";
// True when the byte is one of the 24 NHI letters (so I and O are rejected).
static bool letter(char c) {
    return byte_in(c, LETTERS);
}
// Value of one character: a letter is its 1-based position in LETTERS, a digit its face
// value. Only letters and digits can reach here, so the fallback 0 is never used.
static uint32_t char_value(char c) {
    for (size_t i = 0; LETTERS[i] != '\0'; i++) {
        if (LETTERS[i] == c) {
            return (uint32_t)i + 1;
        }
    }
    return (uint32_t)(unsigned char)((unsigned char)c - '0');
}
static E validate_compact(const char *s, size_t n) {
    // Anything other than digits and upper-case letters is a Characters error.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (n != 7) {
        return E_LENGTH;
    }
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!(letter(s[0]) && letter(s[1]) && letter(s[2]) && is_digits(s + 3, 2))) {
        return E_STRUCTURE;
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if (letter(s[5]) && letter(s[6])) {
        return E_OK;
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!is_digits(s + 5, 2)) {
        return E_STRUCTURE;
    }
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    uint32_t values[6];
    for (size_t i = 0; i < 6; i++) {
        values[i] = char_value(s[i]);
    }
    uint32_t remainder = weighted_sum(values, 6, (const uint32_t[]){7, 6, 5, 4, 3, 2}, 6) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if (remainder == 0) {
        return E_CHECKSUM;
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    if ((11 - remainder) % 10 == (uint32_t)(s[6] - '0')) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_the_original_format(void) {
    // A valid original-format number whose check digit matches.
    expect("ZZZ0024", E_OK);
    // Another valid number with ordinary letters, from the published test range.
    expect("ABC1235", E_OK);
    // The same payload as a valid number with a wrong final digit fails the check.
    expect("ZZZ0017", E_CHECKSUM);
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    expect("ZZI0016", E_STRUCTURE);
    // Lower-case letters are not accepted.
    expect("zzz0016", E_CHARACTERS);
}
static void test_accepts_the_new_format_shape(void) {
    // AAANNAX: the new format is accepted on shape alone.
    expect("ABC12DV", E_OK);
    // A letter then a digit at the end fits neither format.
    expect("ABC12D1", E_STRUCTURE);
    // The letter O is excluded from the alphabet in the new format too.
    expect("ABC12OV", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("ZZZ001", E_LENGTH);
}

// ==== brasil-cartao-nacional-de-saude
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){15}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    char c = s[0];
    if (!(c == '1' || c == '2' || c == '7' || c == '8' || c == '9')) {
        return E_STRUCTURE;
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    uint32_t d[15];
    digits_of(s, n, d);
    uint32_t sum = weighted_sum(d, 15, (const uint32_t[]){15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1}, 15);
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    if (sum % 11 == 0) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_the_weighted_sum(void) {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    expect("700000000000006", E_CHECKSUM);
    // A leading 3 is not a card type that is issued.
    expect("300000000000005", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("70000000000000", E_LENGTH);
}

// ==== cesko-cestovni-pas
static E validate_compact(const char *s, size_t n) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return check_digits(s, n, (const size_t[]){8, 9}, 2);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1234567", E_LENGTH);
}

// ==== kypros-national-passport-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    bool ok;
    if (s[0] == 'E') {
        ok = n == 7;
    } else if (s[0] == 'K') {
        ok = n == 9;
    } else {
        return E_STRUCTURE;
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if (!ok) {
        return E_LENGTH;
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    if (is_digits(s + 1, n - 1)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_accepts_both_generations(void) {
    // An older E-series passport number of seven characters.
    expect("E123456", E_OK);
    // An E-series number with the K-series length is rejected on length.
    expect("E12345678", E_LENGTH);
    // X is not a passport series letter.
    expect("X1234567", E_STRUCTURE);
}

// ==== ellada-dematerialised-securities-system
static E validate_compact(const char *s, size_t n) {
    // Format only: ten digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){10}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456789", E_LENGTH);
}

// ==== espana-tarjeta-sanitaria-individual
static E validate_compact(const char *s, size_t n) {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    if (n >= 8 && n <= 16) {
        return E_OK;
    }
    return E_LENGTH;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("00000000000000000000", E_LENGTH);
}

// ==== eire-individual-health-identifier
static E validate_compact(const char *s, size_t n) {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return check_digits(s, n, (const size_t[]){10}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456789", E_LENGTH);
}

// ==== liechtenstein-national-identity-card-number
/* Checks that s is exactly letters upper-case letters followed by digits digits:
 * a non-alphanumeric or lower-case character is Characters, the wrong total length is
 * Length, and letters and digits in the wrong places are Structure. */
static E letters_then_digits(const char *s, size_t n, size_t letters, size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (n != letters + digits) {
        return E_LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s, letters) && is_digits(s + letters, n - letters)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (letters_then_digits(s, n, 2, 8) == E_OK) {
        return E_OK;
    }
    return letters_then_digits(s, n, 2, 9);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("ID0221435860", E_LENGTH);
    expect("0D022143586", E_STRUCTURE);
}

// ==== liechtenstein-passport-number
/* Checks that s is exactly letters upper-case letters followed by digits digits:
 * a non-alphanumeric or lower-case character is Characters, the wrong total length is
 * Length, and letters and digits in the wrong places are Structure. */
static E letters_then_digits(const char *s, size_t n, size_t letters, size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (n != letters + digits) {
        return E_LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s, letters) && is_digits(s + letters, n - letters)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, n, 1, 5);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("R0053", E_LENGTH);
    expect("000536", E_STRUCTURE);
}

// ==== portugal-passaporte
/* Checks that s is exactly letters upper-case letters followed by digits digits:
 * a non-alphanumeric or lower-case character is Characters, the wrong total length is
 * Length, and letters and digits in the wrong places are Structure. */
static E letters_then_digits(const char *s, size_t n, size_t letters, size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (n != letters + digits) {
        return E_LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s, letters) && is_digits(s + letters, n - letters)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, n, 1, 6);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("C12345", E_LENGTH);
    expect("0123456", E_STRUCTURE);
}

// ==== romania-pasaport
/* Checks that s is exactly letters upper-case letters followed by digits digits:
 * a non-alphanumeric or lower-case character is Characters, the wrong total length is
 * Length, and letters and digits in the wrong places are Structure. */
static E letters_then_digits(const char *s, size_t n, size_t letters, size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (n != letters + digits) {
        return E_LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s, letters) && is_digits(s + letters, n - letters)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, n, 2, 6);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("AB12345", E_LENGTH);
    expect("0B123456", E_STRUCTURE);
}

// ==== slovensko-pas
/* Checks that s is exactly letters upper-case letters followed by digits digits:
 * a non-alphanumeric or lower-case character is Characters, the wrong total length is
 * Length, and letters and digits in the wrong places are Structure. */
static E letters_then_digits(const char *s, size_t n, size_t letters, size_t digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (n != letters + digits) {
        return E_LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    if (is_upper(s, letters) && is_digits(s + letters, n - letters)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return letters_then_digits(s, n, 2, 7);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("AB123456", E_LENGTH);
    expect("0B1234567", E_STRUCTURE);
}

// ==== lietuva-pasas
static E validate_compact(const char *s, size_t n) {
    // Format only: eight digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){8}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1234567", E_LENGTH);
}

// ==== malta-national-identification-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Seven digits plus one suffix letter make eight characters.
    if (n != 8) {
        return E_LENGTH;
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    if (is_digits(s, 7) && byte_in(s[7], "ABGHLMPZ")) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0123456", E_LENGTH);
    expect("A123456M", E_STRUCTURE);
}

// ==== malta-passport-number
static E validate_compact(const char *s, size_t n) {
    // Format only: seven digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){7}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456", E_LENGTH);
}

// ==== nederland-paspoort-nummer
/* Checks the Dutch travel-document number layout: nine digits or upper-case letters
 * (else Characters or Length), two letters first, a digit last, and no letter O anywhere
 * (else Structure). No check digit is published, so none is applied. */
static E dutch_document_number(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The document number is always nine characters.
    if (n != 9) {
        return E_LENGTH;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    bool shape = is_upper(s, 2) && is_digit(s[8]);
    for (size_t i = 0; i < n; i++) {
        if (s[i] == 'O') {
            shape = false;
        }
    }
    // Any deviation from that layout is a Structure error.
    if (shape) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Dutch passports and identity cards share one document-number layout.
    return dutch_document_number(s, n);
}
// TESTS
static void test_rejects_the_letter_o(void) {
    // The letter O is never used in a document number.
    expect("SPOCI2014", E_STRUCTURE);
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", E_STRUCTURE);
    // The last character must be a digit.
    expect("SPECI201X", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("SPECI201", E_LENGTH);
}

// ==== nederland-identiteitskaart-nummer
/* Checks the Dutch travel-document number layout: nine digits or upper-case letters
 * (else Characters or Length), two letters first, a digit last, and no letter O anywhere
 * (else Structure). No check digit is published, so none is applied. */
static E dutch_document_number(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // The document number is always nine characters.
    if (n != 9) {
        return E_LENGTH;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    bool shape = is_upper(s, 2) && is_digit(s[8]);
    for (size_t i = 0; i < n; i++) {
        if (s[i] == 'O') {
            shape = false;
        }
    }
    // Any deviation from that layout is a Structure error.
    if (shape) {
        return E_OK;
    }
    return E_STRUCTURE;
}
static E validate_compact(const char *s, size_t n) {
    // Identity cards use the same document-number layout as Dutch passports.
    return dutch_document_number(s, n);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("IZR12345", E_LENGTH);
    expect("0ZR123456", E_STRUCTURE);
}

// ==== pilipinas-philhealth-identification-number
static E validate_compact(const char *s, size_t n) {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return check_digits(s, n, (const size_t[]){12}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("12345678901", E_LENGTH);
}

// ==== hanguk-jumin-deungnok-beonho
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters), thirteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    uint32_t century;
    char c = s[6];
    if (c == '9' || c == '0') {
        century = 1800;
    } else if (c == '1' || c == '2' || c == '5' || c == '6') {
        century = 1900;
    } else {
        century = 2000;
    }
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (is_calendar_date(century + field(s, 2), field(s + 2, 2), field(s + 4, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_uses_the_century_digit(void) {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", E_OK);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", E_DATE);
}

static void test_covers_worked_cases(void) {
    expect("800101123456", E_LENGTH);
}

// ==== misr-al-raqm-al-qawmi
static E validate_compact(const char *s, size_t n) {
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    static const uint32_t GOVERNORATES[28] = {
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    };
    // Digits only (else Characters), fourteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){14}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    uint32_t century;
    if (s[0] == '2') {
        century = 1900;
    } else if (s[0] == '3') {
        century = 2000;
    } else {
        return E_STRUCTURE;
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!is_calendar_date(century + field(s + 1, 2), field(s + 3, 2), field(s + 5, 2))) {
        return E_DATE;
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    uint32_t governorate = field(s + 7, 2);
    for (size_t i = 0; i < 28; i++) {
        if (GOVERNORATES[i] == governorate) {
            return E_OK;
        }
    }
    return E_STRUCTURE;
}
// TESTS
static void test_checks_century_date_and_governorate(void) {
    // Century digit 1 is not issued.
    expect("19001011234567", E_STRUCTURE);
    // 30 February 1990 is not a real date.
    expect("29002301234567", E_DATE);
    // Governorate 99 does not exist.
    expect("29001019934567", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("2900101123456", E_LENGTH);
}

// ==== viet-nam-can-cuoc-cong-dan
static E validate_compact(const char *s, size_t n) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){12}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("00108012345", E_LENGTH);
}

// ==== pakistan-computerized-national-identity-card
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters), thirteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    if (s[0] >= '1' && s[0] <= '7') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("352021234567", E_LENGTH);
    expect("0520212345671", E_STRUCTURE);
}

// ==== colombia-cedula-de-ciudadania
static E validate_compact(const char *s, size_t n) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return check_digits(s, n, (const size_t[]){6, 7, 8, 9, 10}, 5);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("10203040500", E_LENGTH);
}

// ==== nigeria-national-identification-number
static E validate_compact(const char *s, size_t n) {
    // Format only: eleven digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){11}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1234567890", E_LENGTH);
}

// ==== peru-documento-nacional-de-identidad
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (n != 8 && n != 9) {
        return E_LENGTH;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!is_digits(s, 8)) {
        return E_CHARACTERS;
    }
    // Without the optional check character there is nothing more to verify.
    if (n == 8) {
        return E_OK;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    uint32_t d[8];
    digits_of(s, 8, d);
    size_t r = (size_t)(weighted_sum(d, 8, (const uint32_t[]){3, 2, 7, 6, 5, 4, 3, 2}, 8) % 11);
    char check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if ("65432110987"[r] == check || "KJIHGFEDCBA"[r] == check) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_accepts_with_or_without_the_check_character(void) {
    // The bare eight-digit number has no check to fail.
    expect("10117410", E_OK);
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", E_OK);
    // A wrong check digit is rejected.
    expect("10117410-3", E_CHECKSUM);
}

static void test_covers_worked_cases(void) {
    expect("1011741020", E_LENGTH);
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
static E validate_compact(const char *s, size_t n) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return check_digits(s, n, (const size_t[]){11}, 1);
}
/**
 * As luhn_check_passes(), for a string given by its bytes and length rather than NUL-terminated,
 * so embedded NUL bytes are checked rather than terminating early. False for NULL.
 */
PUBLIC bool luhn_check_passes_n(const char *value, size_t length) {
    if (value == NULL) {
        return false;
    }
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    char buf[COMPACT_STACK_BUFFER];
    size_t n;
    char *s = compact_view(value, length, buf, sizeof buf, &n);
    if (s == NULL) {
        return false;
    }
    bool ok = luhn_valid(s, n);
    if (s != buf) {
        free(s);
    }
    return ok;
}
/**
 * True when the cédula (a NUL-terminated string), separators ignored, passes the Luhn check. A
 * failure is a warning, not a rejection: a few early numbers fail it and are still valid. False
 * for NULL.
 */
PUBLIC bool luhn_check_passes(const char *value) {
    return value != NULL && luhn_check_passes_n(value, strlen(value));
}
// TESTS
static void test_luhn_is_advisory(void) {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", E_OK);
    // The advisory check reports the Luhn failure.
    CHECK(!luhn_check_passes("001-1391820-4"));
    CHECK(luhn_check_passes("001-1391820-5"));
    CHECK(!luhn_check_passes(NULL));
    CHECK(!luhn_check_passes_n(NULL, 0));
    CHECK(luhn_check_passes_n("001-1391820-5", 13));
    CHECK(!luhn_check_passes_n("001-1391820-5\0x", 15));
}

static void test_covers_worked_cases(void) {
    expect("0011391820", E_LENGTH);
}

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

// ==== guatemala-codigo-unico-de-identificacion
static E validate_compact(const char *s, size_t n) {
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    static const uint32_t MUNICIPALITIES[22] = {17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17};
    // Digits only (else Characters), thirteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){13}, 1);
    if (r != E_OK) {
        return r;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    uint32_t department = field(s + 9, 2);
    uint32_t municipality = field(s + 11, 2);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > 22) {
        return E_STRUCTURE;
    }
    uint32_t count = MUNICIPALITIES[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    if (municipality >= 1 && municipality <= count) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_checks_department_and_municipality(void) {
    // Department 23 does not exist.
    expect("2643138602301", E_STRUCTURE);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", E_STRUCTURE);
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", E_OK);
}

static void test_covers_worked_cases(void) {
    expect("264313860010", E_LENGTH);
}

// ==== mauritius-national-identity-card-number
// The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
// Only the first 17 entries (0-9, A-G) can appear as a check character.
static const char ALPHABET[] = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
// Value of a character: its index in ALPHABET (always found, since s is upper alnum).
static uint32_t char_value(char c) {
    for (size_t i = 0; ALPHABET[i] != '\0'; i++) {
        if (ALPHABET[i] == c) {
            return (uint32_t)i;
        }
    }
    return 0;
}
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (n != 14) {
        return E_LENGTH;
    }
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if (!is_upper_letter(s[0]) || !is_digits(s + 1, 12)) {
        return E_STRUCTURE;
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!is_month_day(field(s + 3, 2), field(s + 1, 2))) {
        return E_DATE;
    }
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    uint32_t sum = 0;
    for (size_t i = 0; i < 13; i++) {
        sum += char_value(s[i]) * (uint32_t)(14 - i);
    }
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    size_t index = (size_t)((17 - sum % 17) % 17);
    // The last character (position 13) must be ALPHABET[index], else a Checksum error.
    if (ALPHABET[index] == s[13]) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_date_and_check_character(void) {
    // A wrong check character is rejected.
    expect("J0101801234566", E_CHECKSUM);
    // Day 32 is not a real day of the month.
    expect("J3201801234565", E_DATE);
}

static void test_covers_worked_cases(void) {
    expect("J010180123456", E_LENGTH);
    expect("00101801234565", E_STRUCTURE);
}

// ==== ghana-card-personal-identification-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (n < 12 || n > 14) {
        return E_LENGTH;
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    if (is_upper(s, 3) && is_digits(s + 3, n - 4)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("00000000000000000000", E_LENGTH);
    expect("0HA1234567891", E_STRUCTURE);
}

// ==== ityopya-fayda-identification-number
static E validate_compact(const char *s, size_t n) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){12}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("12345678901", E_LENGTH);
}

// ==== bangladesh-national-identity-card
static E validate_compact(const char *s, size_t n) {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return check_digits(s, n, (const size_t[]){10, 13, 17}, 3);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456789", E_LENGTH);
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
static E validate_compact(const char *s, size_t n) {
    // Digits only (else Characters), fourteen of them (else Length).
    E r = check_digits(s, n, (const size_t[]){14}, 1);
    if (r != E_OK) {
        return r;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    if (s[0] >= '1' && s[0] <= '6') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("3123456789012", E_LENGTH);
    expect("01234567890123", E_STRUCTURE);
}

// ==== sri-lanka-national-identity-card
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    uint32_t day;
    if (n == 10 && is_digits(s, 9) && (s[9] == 'V' || s[9] == 'X')) {
        day = field(s + 2, 3);
    } else if (n == 12 && is_digits(s, n)) {
        day = field(s + 4, 3);
    } else if (n == 10 || n == 12) {
        return E_STRUCTURE;
    } else {
        return E_LENGTH;
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    if ((day >= 1 && day <= 366) || (day >= 501 && day <= 866)) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_accepts_both_forms(void) {
    // The twelve-digit form issued since 2016.
    expect("197419202757", E_OK);
    // Day 399 falls between the male and female ranges.
    expect("743992757V", E_DATE);
    // The old form must end in V or X.
    expect("742192757Q", E_STRUCTURE);
}

static void test_covers_worked_cases(void) {
    expect("742192757", E_LENGTH);
}
