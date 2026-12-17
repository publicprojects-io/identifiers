// ==== al-jazair-al-raqm-al-tarifi-al-watani
static E validate_compact(const char *s, size_t n) {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return check_digits(s, n, (const size_t[]){18}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("10900160123456001", E_LENGTH);
}

// ==== al-kuwayt-al-raqm-al-madani
static E validate_compact(const char *s, size_t n) {
    // A Civil ID number is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[12];
    digits_of(s, n, d);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (!(d[0] >= 2 && d[0] <= 3)) {
        return E_STRUCTURE;
    }
    // Map 2 to 1900 and 3 to 2000.
    uint32_t century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!is_calendar_date(century + field(s + 1, 2), field(s + 3, 2), field(s + 5, 2))) {
        return E_DATE;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    uint32_t check = 11 - weighted_sum(d, 12, (const uint32_t[]){2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}, 11) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    if (check < 10 && check == d[11]) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("29001150123", E_LENGTH);
    expect("190011501239", E_STRUCTURE);
    expect("290013501239", E_DATE);
    expect("290011501238", E_CHECKSUM);
    expect("290011501247", E_OK);
    expect("000000000027", E_STRUCTURE);
}

// ==== al-urdun-al-raqm-al-watani
static E validate_compact(const char *s, size_t n) {
    // Format only: ten digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){10}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("957101234", E_LENGTH);
}

// ==== angola-bilhete-de-identidade
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Nine digits, two characters and three digits make fourteen.
    if (n != 14) {
        return E_LENGTH;
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    if (is_digits(s, 9) && is_digits(s + 11, n - 11)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("000000000LA00", E_LENGTH);
    expect("00000000ALA000", E_STRUCTURE);
    expect("000000000LA00A", E_STRUCTURE);
    expect("12345678901000", E_OK);
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // A FIN is exactly seven characters.
    if (n != 7) {
        return E_LENGTH;
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    for (size_t i = 0; i < n; i++) {
        if (s[i] == 'O') {
            return E_STRUCTURE;
        }
    }
    return E_OK;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("5VBK5V", E_LENGTH);
    expect("5VBK5VO", E_STRUCTURE);
    expect("5VBK5V0", E_OK);
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
static E validate_compact(const char *s, size_t n) {
    // A VOEN is ten digits.
    E r = check_digits(s, n, (const size_t[]){10}, 1);
    if (r != E_OK) {
        return r;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    if (s[9] == '1' || s[9] == '2') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("140005742", E_LENGTH);
    expect("1400057423", E_STRUCTURE);
    expect("1525855852", E_OK);
}

// ==== bharat-ayushman-bharat-health-account-number
static E validate_compact(const char *s, size_t n) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){14}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1234567890123", E_LENGTH);
}

// ==== bharat-permanent-account-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // A PAN is exactly ten characters.
    if (n != 10) {
        return E_LENGTH;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(is_upper(s, 5) && is_digits(s + 5, 4) && is_upper(s + 9, 1))) {
        return E_STRUCTURE;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    if (byte_in(s[3], "ABCFGHJLPT") && field(s + 5, 4) != 0) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("ABCPE1234", E_LENGTH);
    expect("ABCPE12345", E_STRUCTURE);
    expect("ABCXE1234F", E_STRUCTURE);
    expect("ABCPE0000F", E_STRUCTURE);
    expect("ABCCE1234F", E_OK);
}

// ==== kenya-kra-personal-identification-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // A KRA PIN is exactly eleven characters.
    if (n != 11) {
        return E_LENGTH;
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    if ((s[0] == 'A' || s[0] == 'P') && is_digits(s + 1, 9) && is_upper_letter(s[10])) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("A12345678Z", E_LENGTH);
    expect("B123456789Z", E_STRUCTURE);
    expect("A1234567890", E_STRUCTURE);
    expect("P051234567Q", E_OK);
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
static E validate_compact(const char *s, size_t n) {
    // A personal identification number (PIN) is fourteen digits.
    E r = check_digits(s, n, (const size_t[]){14}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return E_STRUCTURE;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    if (is_calendar_date(field(s + 5, 4), field(s + 3, 2), field(s + 1, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("2150119901001", E_LENGTH);
    expect("01501199010012", E_STRUCTURE);
    expect("23002199010012", E_DATE);
    expect("12902200050011", E_OK);
}

// ==== libya-al-raqm-al-watani
static E validate_compact(const char *s, size_t n) {
    // A national number is twelve digits.
    E r = check_digits(s, n, (const size_t[]){12}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return E_STRUCTURE;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    uint32_t year = field(s + 1, 4);
    if (year >= 1900 && year <= 2099) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("11980001234", E_LENGTH);
    expect("319800012345", E_STRUCTURE);
    expect("118800012345", E_STRUCTURE);
    expect("220050012345", E_OK);
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
static E validate_compact(const char *s, size_t n) {
    // A NUIT is nine digits.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    uint32_t d[9];
    digits_of(s, n, d);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    uint32_t remainder = weighted_sum(d, 9, (const uint32_t[]){8, 9, 4, 5, 6, 7, 8, 9}, 8) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    uint32_t check = remainder == 10 ? 1 : remainder;
    if (check == d[8]) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("12345678", E_LENGTH);
    expect("123456784", E_CHECKSUM);
    expect("401626638", E_OK);
    expect("100000131", E_OK);
    expect("100000130", E_CHECKSUM);
}

// ==== mongol-registriin-dugaar
// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү. In UTF-8 every
// one of these 35 letters is exactly two bytes, so the table is read two bytes at a time.
static const char LETTERS[] = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
// True when the two bytes at s[i] and s[i + 1] (both within n) encode one of the letters.
// Comparing whole encodings means an invalid or truncated UTF-8 sequence never matches.
static bool letter_at(const char *s, size_t n, size_t i) {
    if (i + 1 >= n) {
        return false;
    }
    for (size_t k = 0; LETTERS[k] != '\0'; k += 2) {
        if (s[i] == LETTERS[k] && s[i + 1] == LETTERS[k + 1]) {
            return true;
        }
    }
    return false;
}
static E validate_compact(const char *s, size_t n) {
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters. Walk the value one character at a time,
    // counting characters (not bytes) and remembering what kind each one is.
    if (n == 0) {
        return E_CHARACTERS;
    }
    // Kinds of the first ten characters: true for a letter, false for a digit.
    bool is_letter[10];
    size_t count = 0;
    size_t i = 0;
    while (i < n) {
        bool letter;
        if (is_digit(s[i])) {
            letter = false;
            i += 1;
        } else if (letter_at(s, n, i)) {
            letter = true;
            i += 2;
        } else {
            return E_CHARACTERS;
        }
        if (count < 10) {
            is_letter[count] = letter;
        }
        count++;
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (count != 10) {
        return E_LENGTH;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    bool shape = is_letter[0] && is_letter[1];
    for (size_t k = 2; k < 10; k++) {
        shape = shape && !is_letter[k];
    }
    if (!shape) {
        return E_STRUCTURE;
    }
    // The eight digits, now ASCII, are the last eight bytes (each letter is two bytes).
    const char *d = s + 4;
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    uint32_t month = field(d + 2, 2);
    uint32_t year;
    if (month > 20) {
        year = 2000 + field(d, 2);
        month -= 20;
    } else {
        year = 1900 + field(d, 2);
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    if (is_calendar_date(year, month, field(d + 4, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("УБ9001011", E_LENGTH);
    expect("У190010112", E_STRUCTURE);
    expect("УБ90130112", E_DATE);
    expect("ӨҮ02270934", E_OK);
    expect("уб90010112", E_CHARACTERS);
    expect("UB90010112", E_CHARACTERS);
}

// ==== pilipinas-philsys-card-number
static E validate_compact(const char *s, size_t n) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return check_digits(s, n, (const size_t[]){16}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123456789012", E_LENGTH);
}

// ==== qatar-al-raqm-al-shakhsi
static E validate_compact(const char *s, size_t n) {
    // A QID is eleven digits.
    E r = check_digits(s, n, (const size_t[]){11}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    if (s[0] == '2' || s[0] == '3') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("2856341234", E_LENGTH);
    expect("18563412345", E_STRUCTURE);
}

// ==== sakartvelo-piradi-nomeri
static E validate_compact(const char *s, size_t n) {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return check_digits(s, n, (const size_t[]){11}, 1);
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("0100101234", E_LENGTH);
}

// ==== senegal-carte-d-identite-biometrique-cedeao
static E validate_compact(const char *s, size_t n) {
    // A card number is seventeen digits.
    E r = check_digits(s, n, (const size_t[]){17}, 1);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return E_STRUCTURE;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if (is_calendar_date(field(s + 3, 4), field(s + 7, 2), field(s + 9, 2))) {
        return E_OK;
    }
    return E_DATE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("1011980011512345", E_LENGTH);
    expect("30119800115123456", E_STRUCTURE);
    expect("10119800230123456", E_DATE);
    expect("21420000229000011", E_OK);
}

// ==== senegal-numero-d-identification-national
static E validate_compact(const char *s, size_t n) {
    // Thirteen digits, or fourteen with the differentiation index.
    E r = check_digits(s, n, (const size_t[]){13, 14}, 2);
    if (r != E_OK) {
        return r;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] == '1' || s[0] == '2') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("123419850123", E_LENGTH);
    expect("3234198501234", E_STRUCTURE);
    expect("22341985012341", E_OK);
}

// ==== uganda-national-identification-number
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // A NIN is exactly fourteen characters.
    if (n != 14) {
        return E_LENGTH;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    if (is_upper(s, 2) && is_digits(s + 2, 8)) {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("CM90123456ABC", E_LENGTH);
    expect("C190123456ABCD", E_STRUCTURE);
    expect("CM9012345AABCD", E_STRUCTURE);
    expect("CF85012345678X", E_OK);
}

// ==== zambia-national-registration-card-number
static E validate_compact(const char *s, size_t n) {
    // A National Registration Card number is nine digits once the slashes are removed.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    if (s[8] >= '1' && s[8] <= '3') {
        return E_OK;
    }
    return E_STRUCTURE;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("12345678", E_LENGTH);
    expect("123456/78/4", E_STRUCTURE);
    expect("479974/11/3", E_OK);
}

// ==== zimbabwe-national-registration-number
// The check letters in order of remainder, 0 to 22.
static const char LETTERS[] = "ZABCDEFGHJKLMNPQRSTVWXY";
static E validate_compact(const char *s, size_t n) {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!is_upper_alnum(s, n)) {
        return E_CHARACTERS;
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (!(n >= 11 && n <= 12)) {
        return E_LENGTH;
    }
    char letter = s[n - 3];
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(is_digits(s, n - 3) && is_upper_letter(letter) && is_digits(s + n - 2, 2))) {
        return E_STRUCTURE;
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    size_t index = (size_t)modulo(s, n - 3, 23);
    if (LETTERS[index] == letter) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_covers_worked_cases(void) {
    expect("63123456B7", E_LENGTH);
    expect("63123456778", E_STRUCTURE);
    expect("63-123456C78", E_CHECKSUM);
    expect("70-128273H70", E_OK);
    expect("70-1282730L70", E_OK);
    expect("08-123456S08", E_OK);
}
