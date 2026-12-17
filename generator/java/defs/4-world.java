// ==== al-jazair-al-raqm-al-tarifi-al-watani
private static ErrorKind validateCompact(String s) {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return checkDigits(s, 18);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("10900160123456001", ErrorKind.LENGTH);
}

// ==== al-kuwayt-al-raqm-al-madani
private static ErrorKind validateCompact(String s) {
    // A Civil ID number is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] < 2 || d[0] > 3) {
        return ErrorKind.STRUCTURE;
    }
    // Map 2 to 1900 and 3 to 2000.
    int century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)), field(s.substring(5, 7)))) {
        return ErrorKind.DATE;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    int check = 11 - weightedSum(d, new int[] {2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2}) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return check < 10 && check == d[11] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("29001150123", ErrorKind.LENGTH);
    expect("190011501239", ErrorKind.STRUCTURE);
    expect("290013501239", ErrorKind.DATE);
    expect("290011501238", ErrorKind.CHECKSUM);
    expect("290011501247", null);
    expect("000000000027", ErrorKind.STRUCTURE);
}

// ==== al-urdun-al-raqm-al-watani
private static ErrorKind validateCompact(String s) {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, 10);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("957101234", ErrorKind.LENGTH);
}

// ==== angola-bilhete-de-identidade
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Nine digits, two characters and three digits make fourteen.
    if (s.length() != 14) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    return isDigits(s.substring(0, 9)) && isDigits(s.substring(11)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("000000000LA00", ErrorKind.LENGTH);
    expect("00000000ALA000", ErrorKind.STRUCTURE);
    expect("000000000LA00A", ErrorKind.STRUCTURE);
    expect("12345678901000", null);
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // A FIN is exactly seven characters.
    if (s.length() != 7) {
        return ErrorKind.LENGTH;
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    return s.indexOf('O') >= 0 ? ErrorKind.STRUCTURE : null;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("5VBK5V", ErrorKind.LENGTH);
    expect("5VBK5VO", ErrorKind.STRUCTURE);
    expect("5VBK5V0", null);
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private static ErrorKind validateCompact(String s) {
    // A VOEN is ten digits.
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    char type = s.charAt(9);
    return type == '1' || type == '2' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("140005742", ErrorKind.LENGTH);
    expect("1400057423", ErrorKind.STRUCTURE);
    expect("1525855852", null);
}

// ==== bharat-ayushman-bharat-health-account-number
private static ErrorKind validateCompact(String s) {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, 14);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567890123", ErrorKind.LENGTH);
}

// ==== bharat-permanent-account-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // A PAN is exactly ten characters.
    if (s.length() != 10) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s.substring(0, 5)) && isDigits(s.substring(5, 9)) && isUpper(s.substring(9)))) {
        return ErrorKind.STRUCTURE;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return "ABCFGHJLPT".indexOf(s.charAt(3)) >= 0 && field(s.substring(5, 9)) != 0 ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("ABCPE1234", ErrorKind.LENGTH);
    expect("ABCPE12345", ErrorKind.STRUCTURE);
    expect("ABCXE1234F", ErrorKind.STRUCTURE);
    expect("ABCPE0000F", ErrorKind.STRUCTURE);
    expect("ABCCE1234F", null);
}

// ==== kenya-kra-personal-identification-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // A KRA PIN is exactly eleven characters.
    if (s.length() != 11) {
        return ErrorKind.LENGTH;
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    char first = s.charAt(0);
    char last = s.charAt(10);
    if ((first == 'A' || first == 'P') && isDigits(s.substring(1, 10)) && last >= 'A' && last <= 'Z') {
        return null;
    }
    return ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("A12345678Z", ErrorKind.LENGTH);
    expect("B123456789Z", ErrorKind.STRUCTURE);
    expect("A1234567890", ErrorKind.STRUCTURE);
    expect("P051234567Q", null);
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private static ErrorKind validateCompact(String s) {
    // A personal identification number (PIN) is fourteen digits.
    ErrorKind shape = checkDigits(s, 14);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    char sex = s.charAt(0);
    if (sex != '1' && sex != '2') {
        return ErrorKind.STRUCTURE;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return isCalendarDate(field(s.substring(5, 9)), field(s.substring(3, 5)), field(s.substring(1, 3))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("2150119901001", ErrorKind.LENGTH);
    expect("01501199010012", ErrorKind.STRUCTURE);
    expect("23002199010012", ErrorKind.DATE);
    expect("12902200050011", null);
}

// ==== libya-al-raqm-al-watani
private static ErrorKind validateCompact(String s) {
    // A national number is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    char sex = s.charAt(0);
    if (sex != '1' && sex != '2') {
        return ErrorKind.STRUCTURE;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    int year = field(s.substring(1, 5));
    return year >= 1900 && year <= 2099 ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("11980001234", ErrorKind.LENGTH);
    expect("319800012345", ErrorKind.STRUCTURE);
    expect("118800012345", ErrorKind.STRUCTURE);
    expect("220050012345", null);
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
private static ErrorKind validateCompact(String s) {
    // A NUIT is nine digits.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    int remainder = weightedSum(d, new int[] {8, 9, 4, 5, 6, 7, 8, 9}) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    int check = remainder == 10 ? 1 : remainder;
    return check == d[8] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("12345678", ErrorKind.LENGTH);
    expect("123456784", ErrorKind.CHECKSUM);
    expect("401626638", null);
    expect("100000131", null);
    expect("100000130", ErrorKind.CHECKSUM);
}

// ==== mongol-registriin-dugaar
// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
private static final String LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
/** True when the code point is one of the 35 Mongolian Cyrillic upper-case letters. */
private static boolean letter(int c) {
    return LETTERS.indexOf(c) >= 0;
}
/** True when the code point is an ASCII digit. */
private static boolean asciiDigit(int c) {
    return c >= '0' && c <= '9';
}
private static ErrorKind validateCompact(String s) {
    int[] chars = s.codePoints().toArray();
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if (chars.length == 0) {
        return ErrorKind.CHARACTERS;
    }
    for (int c : chars) {
        if (!(asciiDigit(c) || letter(c))) {
            return ErrorKind.CHARACTERS;
        }
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (chars.length != 10) {
        return ErrorKind.LENGTH;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    boolean shape = letter(chars[0]) && letter(chars[1]);
    for (int i = 2; i < 10; i++) {
        shape = shape && asciiDigit(chars[i]);
    }
    if (!shape) {
        return ErrorKind.STRUCTURE;
    }
    // The eight digits, now ASCII, so byte positions are character positions.
    String d = new String(chars, 2, 8);
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    int month = field(d.substring(2, 4));
    int year;
    if (month > 20) {
        year = 2000 + field(d.substring(0, 2));
        month -= 20;
    } else {
        year = 1900 + field(d.substring(0, 2));
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return isCalendarDate(year, month, field(d.substring(4, 6))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("УБ9001011", ErrorKind.LENGTH);
    expect("У190010112", ErrorKind.STRUCTURE);
    expect("УБ90130112", ErrorKind.DATE);
    expect("ӨҮ02270934", null);
    expect("уб90010112", ErrorKind.CHARACTERS);
    expect("UB90010112", ErrorKind.CHARACTERS);
}

// ==== pilipinas-philsys-card-number
private static ErrorKind validateCompact(String s) {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, 16);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456789012", ErrorKind.LENGTH);
}

// ==== qatar-al-raqm-al-shakhsi
private static ErrorKind validateCompact(String s) {
    // A QID is eleven digits.
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    char century = s.charAt(0);
    return century == '2' || century == '3' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("2856341234", ErrorKind.LENGTH);
    expect("18563412345", ErrorKind.STRUCTURE);
}

// ==== sakartvelo-piradi-nomeri
private static ErrorKind validateCompact(String s) {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, 11);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0100101234", ErrorKind.LENGTH);
}

// ==== senegal-carte-d-identite-biometrique-cedeao
private static ErrorKind validateCompact(String s) {
    // A card number is seventeen digits.
    ErrorKind shape = checkDigits(s, 17);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    char sex = s.charAt(0);
    if (sex != '1' && sex != '2') {
        return ErrorKind.STRUCTURE;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return isCalendarDate(field(s.substring(3, 7)), field(s.substring(7, 9)), field(s.substring(9, 11))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1011980011512345", ErrorKind.LENGTH);
    expect("30119800115123456", ErrorKind.STRUCTURE);
    expect("10119800230123456", ErrorKind.DATE);
    expect("21420000229000011", null);
}

// ==== senegal-numero-d-identification-national
private static ErrorKind validateCompact(String s) {
    // Thirteen digits, or fourteen with the differentiation index.
    ErrorKind shape = checkDigits(s, 13, 14);
    if (shape != null) {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    char sex = s.charAt(0);
    return sex == '1' || sex == '2' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123419850123", ErrorKind.LENGTH);
    expect("3234198501234", ErrorKind.STRUCTURE);
    expect("22341985012341", null);
}

// ==== uganda-national-identification-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // A NIN is exactly fourteen characters.
    if (s.length() != 14) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return isUpper(s.substring(0, 2)) && isDigits(s.substring(2, 10)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("CM90123456ABC", ErrorKind.LENGTH);
    expect("C190123456ABCD", ErrorKind.STRUCTURE);
    expect("CM9012345AABCD", ErrorKind.STRUCTURE);
    expect("CF85012345678X", null);
}

// ==== zambia-national-registration-card-number
private static ErrorKind validateCompact(String s) {
    // A National Registration Card number is nine digits once the slashes are removed.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    char category = s.charAt(8);
    return category >= '1' && category <= '3' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("12345678", ErrorKind.LENGTH);
    expect("123456/78/4", ErrorKind.STRUCTURE);
    expect("479974/11/3", null);
}

// ==== zimbabwe-national-registration-number
// The check letters in order of remainder, 0 to 22.
private static final String LETTERS = "ZABCDEFGHJKLMNPQRSTVWXY";
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (s.length() < 11 || s.length() > 12) {
        return ErrorKind.LENGTH;
    }
    int n = s.length();
    char letter = s.charAt(n - 3);
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(isDigits(s.substring(0, n - 3)) && letter >= 'A' && letter <= 'Z' && isDigits(s.substring(n - 2)))) {
        return ErrorKind.STRUCTURE;
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    int index = modulo(s.substring(0, n - 3), 23);
    return LETTERS.charAt(index) == letter ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("63123456B7", ErrorKind.LENGTH);
    expect("63123456778", ErrorKind.STRUCTURE);
    expect("63-123456C78", ErrorKind.CHECKSUM);
    expect("70-128273H70", null);
    expect("70-1282730L70", null);
    expect("08-123456S08", null);
}
