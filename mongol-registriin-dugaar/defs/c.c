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
