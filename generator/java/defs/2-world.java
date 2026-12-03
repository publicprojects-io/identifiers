// ==== canada-social-insurance-number
private static ErrorKind validateCompact(String s) {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksLuhnDigit() {
    expect("046 454 286", null);
    expect("046 454 287", ErrorKind.CHECKSUM);
}

// ==== australia-tax-file-number
private static ErrorKind validateCompact(String s) {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (weightedSum(digitsOf(s), new int[] {1, 4, 3, 7, 5, 8, 6, 9, 10}) % 11 == 0) {
        return null;
    }
    return ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksNineDigitWeights() {
    expect("123 456 782", null);
    expect("123 456 78", ErrorKind.LENGTH);
    expect("123 456 783", ErrorKind.CHECKSUM);
}

// ==== bharat-aadhaar
private static ErrorKind validateCompact(String s) {
    // An Aadhaar number is always twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.startsWith("0") || s.startsWith("1")) {
        return ErrorKind.STRUCTURE;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return verhoeffValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void rejectsALeadingOneAndAWrongCheck() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", ErrorKind.STRUCTURE);
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", ErrorKind.CHECKSUM);
}

// ==== chile-rol-unico-nacional
private static ErrorKind validateCompact(String s) {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    boolean shape = !s.isEmpty();
    for (int i = 0; shape && i < s.length() - 1; i++) {
        char c = s.charAt(i);
        shape = c >= '0' && c <= '9';
    }
    if (shape) {
        char c = s.charAt(s.length() - 1);
        shape = (c >= '0' && c <= '9') || c == 'K';
    }
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape) {
        return ErrorKind.CHARACTERS;
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (s.length() < 2 || s.length() > 9) {
        return ErrorKind.LENGTH;
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    int[] body = digitsOf(s.substring(0, s.length() - 1));
    int sum = 0;
    for (int i = 0; i < body.length; i++) {
        sum += body[body.length - 1 - i] * (2 + i % 6);
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    int n = 11 - sum % 11;
    char expected = n == 11 ? '0' : n == 10 ? 'K' : (char) ('0' + n);
    // The computed character must equal the last character as given, else Checksum.
    return expected == s.charAt(s.length() - 1) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksShortBodyAndKOrZeroCheck() {
    expect("1-9", null);
    expect("100008-K", null);
    expect("100002-0", null);
    expect("100008-k", ErrorKind.CHARACTERS);
    expect("12.345.678-0", ErrorKind.CHECKSUM);
}

// ==== uruguay-cedula-de-identidad
private static ErrorKind validateCompact(String s) {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    ErrorKind shape = checkDigits(s, 7, 8);
    if (shape != null) {
        return shape;
    }
    // The body is everything but the last (check) digit.
    int[] given = digitsOf(s.substring(0, s.length() - 1));
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    int[] body = new int[7];
    System.arraycopy(given, 0, body, 7 - given.length, given.length);
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    int check = (10 - weightedSum(body, new int[] {2, 9, 8, 7, 6, 3, 4}) % 10) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    return check == number(s.substring(s.length() - 1)) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksSixAndSevenDigitBodies() {
    expect("1.234.567-2", null);
    expect("123.456-1", null);
    expect("123.456-2", ErrorKind.CHECKSUM);
}

// ==== ecuador-cedula-de-identidad
private static ErrorKind validateCompact(String s) {
    // A cédula is exactly ten digits.
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    int province = field(s.substring(0, 2));
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5) {
        return ErrorKind.STRUCTURE;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    int sum = 0;
    for (int i = 0; i < 9; i++) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        int product = d[i] * (i % 2 == 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - sum % 10) % 10 == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksProvinceAbroadAndPersonDigit() {
    expect("1710034065", null);
    expect("3010034068", null);
    expect("2510034065", ErrorKind.STRUCTURE);
    expect("1760034065", ErrorKind.STRUCTURE);
    expect("1710034066", ErrorKind.CHECKSUM);
}

// ==== argentina-codigo-unico-de-identificacion-laboral
private static ErrorKind validateCompact(String s) {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    ErrorKind shape = checkDigits(s, 11);
    if (shape != null) {
        return shape;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (!java.util.List.of("20", "23", "24", "27", "30", "33", "34").contains(s.substring(0, 2))) {
        return ErrorKind.STRUCTURE;
    }
    int[] d = digitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    int n = 11 - weightedSum(d, new int[] {5, 4, 3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    int check = n == 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("2012345678", ErrorKind.LENGTH);
    expect("00123456786", ErrorKind.STRUCTURE);
    expect("30123456786", ErrorKind.CHECKSUM);
}

// ==== mexico-clave-unica-de-registro-de-poblacion
private static ErrorKind validateCompact(String s) {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if (s.isEmpty() || !s.codePoints().allMatch(c -> (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || c == 'Ñ')) {
        return ErrorKind.CHARACTERS;
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (s.codePointCount(0, s.length()) != 18) {
        return ErrorKind.LENGTH;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.indexOf('Ñ') >= 0) {
        return ErrorKind.STRUCTURE;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    char sex = s.charAt(10);
    boolean shape = isUpper(s.substring(0, 4))
        && isDigits(s.substring(4, 10))
        && (sex == 'H' || sex == 'M' || sex == 'X')
        && isUpper(s.substring(11, 16))
        && isUpperAlnum(s.substring(16, 17))
        && isDigits(s.substring(17, 18));
    // A character of the right kind in the wrong place is Structure.
    if (!shape) {
        return ErrorKind.STRUCTURE;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s.substring(6, 8)), field(s.substring(8, 10)))) {
        return ErrorKind.DATE;
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    int sum = 0;
    for (int i = 0; i < 17; i++) {
        sum += curpValue(s.charAt(i)) * (18 - i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - sum % 10) % 10 == s.charAt(17) - '0' ? null : ErrorKind.CHECKSUM;
}
/** The value of a CURP character (a digit or an ASCII upper-case letter) in the checksum alphabet. */
private static int curpValue(char c) {
    if (c >= '0' && c <= '9') {
        return c - '0';
    }
    if (c >= 'A' && c <= 'N') {
        return c - 'A' + 10;
    }
    return c - 'A' + 11;
}
private static String compactUnchecked(String value) {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("GODE561231HDFRRN0", ErrorKind.LENGTH);
    expect("0ODE561231HDFRRN00", ErrorKind.STRUCTURE);
    expect("GODE560231HDFRRN00", ErrorKind.DATE);
    expect("AODE561231HDFRRN00", ErrorKind.CHECKSUM);
}

@Test
void checksSexLetterAndEnye() {
    expect("GODE560229XDFRRN04", null);
    expect("GODE561231\u00d1DFRRN00", ErrorKind.STRUCTURE);
    expect("GODE561231ZDFRRN00", ErrorKind.STRUCTURE);
}

// ==== south-africa-identity-number
private static ErrorKind validateCompact(String s) {
    // A South African ID number is thirteen digits.
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s.charAt(10) != '0' && s.charAt(10) != '1') {
        return ErrorKind.STRUCTURE;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("8001015009287", ErrorKind.STRUCTURE);
}

// ==== singapore-national-registration-identity-card
private static ErrorKind validateCompact(String s) {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    char first = s.charAt(0);
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    boolean prefix = first == 'S' || first == 'T' || first == 'F' || first == 'G';
    if (!prefix || !isDigits(s.substring(1, 8)) || !isUpper(s.substring(8, 9))) {
        return ErrorKind.STRUCTURE;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    int offset = first == 'T' || first == 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    int sum = weightedSum(digitsOf(s.substring(1, 8)), new int[] {2, 7, 6, 5, 4, 3, 2}) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    String table = first == 'S' || first == 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table.charAt(sum % 11) == s.charAt(8) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("S1234567", ErrorKind.LENGTH);
    expect("01234567D", ErrorKind.STRUCTURE);
    expect("F1234567D", ErrorKind.CHECKSUM);
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private static ErrorKind validateCompact(String s) {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // One letter and nine digits: ten characters.
    if (s.length() != 10) {
        return ErrorKind.LENGTH;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    char sex = s.charAt(1);
    boolean sexOk = sex == '1' || sex == '2' || sex == '8' || sex == '9';
    if (!isUpper(s.substring(0, 1)) || !sexOk || !isDigits(s.substring(1))) {
        return ErrorKind.STRUCTURE;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    String letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    int code = Math.max(letters.indexOf(s.charAt(0)), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    int[] d = digitsOf(s.substring(1));
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    int sum = code / 10 + code % 10 * 9 + weightedSum(d, new int[] {8, 7, 6, 5, 4, 3, 2, 1}) + d[8];
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0123456789", ErrorKind.STRUCTURE);
    expect("B123456789", ErrorKind.CHECKSUM);
}

// ==== nihon-kojin-bango
private static ErrorKind validateCompact(String s) {
    // An Individual Number (My Number) is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    int[] d = digitsOf(s.substring(0, 11));
    int[] weights = {2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6};
    int sum = 0;
    for (int i = 0; i < 11; i++) {
        sum += d[10 - i] * weights[i];
    }
    int remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    int check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return check == number(s.substring(11)) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksRemaindersZeroAndOne() {
    expect("1234 5678 9018", null);
    expect("100000000080", null);
    expect("100000000030", null);
    expect("1234 5678 9019", ErrorKind.CHECKSUM);
}

// ==== zhongguo-jumin-shenfenzheng-haoma
private static ErrorKind validateCompact(String s) {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    boolean shape = !s.isEmpty();
    for (int i = 0; shape && i < s.length() - 1; i++) {
        char c = s.charAt(i);
        shape = c >= '0' && c <= '9';
    }
    if (shape) {
        char c = s.charAt(s.length() - 1);
        shape = (c >= '0' && c <= '9') || c == 'X';
    }
    if (!shape) {
        return ErrorKind.CHARACTERS;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length() != 18) {
        return ErrorKind.LENGTH;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.substring(6, 10)), field(s.substring(10, 12)), field(s.substring(12, 14)))) {
        return ErrorKind.DATE;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    int[] weights = {7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2};
    // The weighted sum modulo 11 selects the check character.
    int index = weightedSum(digitsOf(s.substring(0, 17)), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432".charAt(index) == s.charAt(17) ? null : ErrorKind.CHECKSUM;
}
private static String compactUnchecked(String value) {
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("01010519491231002X", ErrorKind.CHECKSUM);
}

@Test
void checksCheckXAndLeapYears() {
    expect("11010519491231002X", null);
    expect("110105200002290021", null);
    expect("11010519000229002X", ErrorKind.DATE);
    expect("11010519491231002x", ErrorKind.CHARACTERS);
    expect("110105491231002", ErrorKind.LENGTH);
}

// ==== yisrael-teudat-zehut
private static ErrorKind validateCompact(String s) {
    // The full nine-digit form, including leading zeros, is required.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    int[] d = digitsOf(s);
    int total = 0;
    for (int i = 0; i < d.length; i++) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        int product = d[i] * (i % 2 == 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksNineDigitsAndLuhn() {
    expect("000000018", null);
    expect("18", ErrorKind.LENGTH);
    expect("000000019", ErrorKind.CHECKSUM);
}

// ==== iran-kod-e-melli
private static ErrorKind validateCompact(String s) {
    // A national code is ten digits (the first three identify the issuing office).
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if (s.chars().allMatch(c -> c == s.charAt(0))) {
        return ErrorKind.STRUCTURE;
    }
    int[] d = digitsOf(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    int remainder = weightedSum(d, new int[] {10, 9, 8, 7, 6, 5, 4, 3, 2}) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    int check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksRepeatedDigitsAndLowRemainders() {
    expect("0499370899", null);
    expect("0499370090", null);
    expect("0499370041", null);
    expect("1111111111", ErrorKind.STRUCTURE);
    expect("0499370890", ErrorKind.CHECKSUM);
}

// ==== al-imarat-raqm-al-huwiyah
private static ErrorKind validateCompact(String s) {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    ErrorKind shape = checkDigits(s, 15);
    if (shape != null) {
        return shape;
    }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!s.startsWith("784")) {
        return ErrorKind.STRUCTURE;
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("084198012345678", ErrorKind.STRUCTURE);
    expect("784098012345678", ErrorKind.CHECKSUM);
}

// ==== hong-kong-identity-card
private static ErrorKind validateCompact(String s) {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The number of leading letters: one for most cards, two for some later series.
    int letters = 0;
    while (letters < s.length() && s.charAt(letters) >= 'A' && s.charAt(letters) <= 'Z') {
        letters++;
    }
    char last = s.charAt(s.length() - 1);
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    boolean shape = letters >= 1
        && letters <= 2
        && s.length() == letters + 7
        && isDigits(s.substring(letters, letters + 6))
        && ((last >= '0' && last <= '9') || last == 'A');
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        return s.length() >= 8 && s.length() <= 9 ? ErrorKind.STRUCTURE : ErrorKind.LENGTH;
    }
    // Letter values: A is 10 through Z at 35.
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. The character at index
    // letters - 1 is the last letter.
    int[] values = new int[8];
    values[0] = letters == 1 ? 36 : s.charAt(0) - 'A' + 10;
    values[1] = s.charAt(letters - 1) - 'A' + 10;
    // Then the six digits, giving eight values in all.
    System.arraycopy(digitsOf(s.substring(letters, letters + 6)), 0, values, 2, 6);
    // The eight values are weighted 9 down to 2 from the left.
    int sum = weightedSum(values, new int[] {9, 8, 7, 6, 5, 4, 3, 2});
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    int n = 11 - sum % 11;
    char expected = n == 11 ? '0' : n == 10 ? 'A' : (char) ('0' + n);
    // The computed character must equal the last character, else Checksum.
    return expected == last ? null : ErrorKind.CHECKSUM;
}
private static String compactUnchecked(String value) {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return stripSeparators(value).replace("(", "").replace(")", "");
}
// TESTS
@Test
void checksOneAndTwoLetterPrefixes() {
    expect("A123456(3)", null);
    expect("AB123402(A)", null);
    expect("A123404(0)", null);
    expect("ABC12345(6)", ErrorKind.STRUCTURE);
    expect("A123456(B)", ErrorKind.STRUCTURE);
    expect("A123456(4)", ErrorKind.CHECKSUM);
}

// ==== prathet-thai-lek-prajam-tua-prachachon
private static ErrorKind validateCompact(String s) {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    int sum = weightedSum(d, new int[] {13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2});
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - sum % 11) % 10 == d[12] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0101700203514", ErrorKind.CHECKSUM);
}

// ==== australia-individual-healthcare-identifier
private static ErrorKind validateCompact(String s) {
    // An IHI is sixteen digits, in the same format as a card number.
    ErrorKind shape = checkDigits(s, 16);
    if (shape != null) {
        return shape;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.startsWith("800360")) {
        return ErrorKind.STRUCTURE;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("800360876543210", ErrorKind.LENGTH);
    expect("0003608765432109", ErrorKind.STRUCTURE);
    expect("8003600765432109", ErrorKind.CHECKSUM);
}

// ==== united-states-social-security-number
private static ErrorKind validateCompact(String s) {
    // An SSN is nine digits.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // Digits 1-3 are the area number.
    int area = field(s.substring(0, 3));
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s.substring(3, 5).equals("00") || s.substring(5).equals("0000")) {
        return ErrorKind.STRUCTURE;
    }
    return null;
}
// TESTS
@Test
void checksExcludedAreaGroupAndSerial() {
    expect("123-45-6789", null);
    expect("000-45-6789", ErrorKind.STRUCTURE);
    expect("666-45-6789", ErrorKind.STRUCTURE);
    expect("900-45-6789", ErrorKind.STRUCTURE);
    expect("123-00-6789", ErrorKind.STRUCTURE);
    expect("123-45-0000", ErrorKind.STRUCTURE);
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
private static ErrorKind validateCompact(String s) {
    // An IIN is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    int[] d = digitsOf(s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6) {
        return ErrorKind.STRUCTURE;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    int century = 1800 + (d[6] - 1) / 2 * 100;
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!isCalendarDate(century + field(s.substring(0, 2)), field(s.substring(2, 4)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    int check = weightedSum(d, new int[] {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11}) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = weightedSum(d, new int[] {3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2}) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("050101300016", ErrorKind.CHECKSUM);
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private static ErrorKind validateCompact(String s) {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // Java ints are signed, so the negative first weight needs no special type.
    int[] d = digitsOf(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    int sum = weightedSum(d, new int[] {-1, 5, 7, 9, 4, 6, 10, 5, 7});
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return Math.floorMod(sum, 11) % 10 == d[9] ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("300632185", ErrorKind.LENGTH);
    expect("0006321856", ErrorKind.CHECKSUM);
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
private static ErrorKind validateCompact(String s) {
    // Both the national ID and the iqama are ten digits.
    ErrorKind shape = checkDigits(s, 10);
    if (shape != null) {
        return shape;
    }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (!s.startsWith("1") && !s.startsWith("2")) {
        return ErrorKind.STRUCTURE;
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0000000008", ErrorKind.STRUCTURE);
    expect("2000000008", ErrorKind.CHECKSUM);
}

// ==== malaysia-kad-pengenalan
private static ErrorKind validateCompact(String s) {
    // A MyKad number is twelve digits.
    ErrorKind shape = checkDigits(s, 12);
    if (shape != null) {
        return shape;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6))) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void checksMonthDayAndLeapDay() {
    expect("800101-14-5678", null);
    expect("990229-14-5678", null);
    expect("800230-14-5678", ErrorKind.DATE);
}

// ==== indonesia-nomor-induk-kependudukan
private static ErrorKind validateCompact(String s) {
    // A NIK is sixteen digits.
    ErrorKind shape = checkDigits(s, 16);
    if (shape != null) {
        return shape;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.startsWith("00")) {
        return ErrorKind.STRUCTURE;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    int day = field(s.substring(6, 8));
    if (day > 40) {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return isMonthDay(field(s.substring(8, 10)), day) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0071014501800001", ErrorKind.STRUCTURE);
}
