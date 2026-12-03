// ==== aotearoa-national-health-index
// The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
// A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
private static final String LETTERS = "ABCDEFGHJKLMNPQRSTUVWXYZ";
/** True when the character is one of the 24 NHI letters (so I and O are rejected). */
private static boolean letter(char c) {
    return LETTERS.indexOf(c) >= 0;
}
private static ErrorKind validateCompact(String s) {
    // Anything other than digits and upper-case letters is a Characters error.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (s.length() != 7) {
        return ErrorKind.LENGTH;
    }
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!(letter(s.charAt(0)) && letter(s.charAt(1)) && letter(s.charAt(2)) && isDigits(s.substring(3, 5)))) {
        return ErrorKind.STRUCTURE;
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if (letter(s.charAt(5)) && letter(s.charAt(6))) {
        return null;
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!isDigits(s.substring(5, 7))) {
        return ErrorKind.STRUCTURE;
    }
    // Value of one character: a letter is its 1-based position in LETTERS, a digit its face
    // value. Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    int[] values = new int[6];
    for (int i = 0; i < 6; i++) {
        char c = s.charAt(i);
        int position = LETTERS.indexOf(c);
        values[i] = position >= 0 ? position + 1 : c - '0';
    }
    int remainder = weightedSum(values, new int[] {7, 6, 5, 4, 3, 2}) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if (remainder == 0) {
        return ErrorKind.CHECKSUM;
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    return (11 - remainder) % 10 == s.charAt(6) - '0' ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksTheOriginalFormat() {
    // A valid original-format number whose check digit matches.
    expect("ZZZ0024", null);
    // Another valid number with ordinary letters, from the published test range.
    expect("ABC1235", null);
    // The same payload as a valid number with a wrong final digit fails the check.
    expect("ZZZ0017", ErrorKind.CHECKSUM);
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    expect("ZZI0016", ErrorKind.STRUCTURE);
    // Lower-case letters are not accepted.
    expect("zzz0016", ErrorKind.CHARACTERS);
}
@Test
void acceptsTheNewFormatShape() {
    // AAANNAX: the new format is accepted on shape alone.
    expect("ABC12DV", null);
    // A letter then a digit at the end fits neither format.
    expect("ABC12D1", ErrorKind.STRUCTURE);
    // The letter O is excluded from the alphabet in the new format too.
    expect("ABC12OV", ErrorKind.STRUCTURE);
}

@Test
void coversWorkedCases() {
    expect("ZZZ001", ErrorKind.LENGTH);
}

// ==== brasil-cartao-nacional-de-saude
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    ErrorKind shape = checkDigits(s, 15);
    if (shape != null) {
        return shape;
    }
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if ("12789".indexOf(s.charAt(0)) < 0) {
        return ErrorKind.STRUCTURE;
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    int[] weights = new int[15];
    for (int i = 0; i < 15; i++) {
        weights[i] = 15 - i;
    }
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    return weightedSum(digitsOf(s), weights) % 11 == 0 ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksTheWeightedSum() {
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    expect("700000000000006", ErrorKind.CHECKSUM);
    // A leading 3 is not a card type that is issued.
    expect("300000000000005", ErrorKind.STRUCTURE);
}

@Test
void coversWorkedCases() {
    expect("70000000000000", ErrorKind.LENGTH);
}

// ==== cesko-cestovni-pas
private static ErrorKind validateCompact(String s) {
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return checkDigits(s, 8, 9);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567", ErrorKind.LENGTH);
}

// ==== kypros-national-passport-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    boolean ok;
    switch (s.charAt(0)) {
        case 'E' -> ok = s.length() == 7;
        case 'K' -> ok = s.length() == 9;
        default -> {
            return ErrorKind.STRUCTURE;
        }
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if (!ok) {
        return ErrorKind.LENGTH;
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    return isDigits(s.substring(1)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void acceptsBothGenerations() {
    // An older E-series passport number of seven characters.
    expect("E123456", null);
    // An E-series number with the K-series length is rejected on length.
    expect("E12345678", ErrorKind.LENGTH);
    // X is not a passport series letter.
    expect("X1234567", ErrorKind.STRUCTURE);
}

// ==== ellada-dematerialised-securities-system
private static ErrorKind validateCompact(String s) {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, 10);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456789", ErrorKind.LENGTH);
}

// ==== espana-tarjeta-sanitaria-individual
private static ErrorKind validateCompact(String s) {
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.length() >= 8 && s.length() <= 16 ? null : ErrorKind.LENGTH;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("00000000000000000000", ErrorKind.LENGTH);
}

// ==== eire-individual-health-identifier
private static ErrorKind validateCompact(String s) {
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return checkDigits(s, 10);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456789", ErrorKind.LENGTH);
}

// ==== liechtenstein-national-identity-card-number
private static ErrorKind validateCompact(String s) {
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    if (lettersThenDigits(s, 2, 8) == null) {
        return null;
    }
    return lettersThenDigits(s, 2, 9);
}
/**
 * Checks that {@code s} is exactly {@code letters} upper-case letters followed by {@code digits}
 * digits: a non-alphanumeric or lower-case character is {@code CHARACTERS}, the wrong total
 * length is {@code LENGTH}, and letters and digits in the wrong places are {@code STRUCTURE}.
 */
private static ErrorKind lettersThenDigits(String s, int letters, int digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (s.length() != letters + digits) {
        return ErrorKind.LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.substring(0, letters)) && isDigits(s.substring(letters)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("ID0221435860", ErrorKind.LENGTH);
    expect("0D022143586", ErrorKind.STRUCTURE);
}

// ==== liechtenstein-passport-number
private static ErrorKind validateCompact(String s) {
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 1, 5);
}
/**
 * Checks that {@code s} is exactly {@code letters} upper-case letters followed by {@code digits}
 * digits: a non-alphanumeric or lower-case character is {@code CHARACTERS}, the wrong total
 * length is {@code LENGTH}, and letters and digits in the wrong places are {@code STRUCTURE}.
 */
private static ErrorKind lettersThenDigits(String s, int letters, int digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (s.length() != letters + digits) {
        return ErrorKind.LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.substring(0, letters)) && isDigits(s.substring(letters)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("R0053", ErrorKind.LENGTH);
    expect("000536", ErrorKind.STRUCTURE);
}

// ==== portugal-passaporte
private static ErrorKind validateCompact(String s) {
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 1, 6);
}
/**
 * Checks that {@code s} is exactly {@code letters} upper-case letters followed by {@code digits}
 * digits: a non-alphanumeric or lower-case character is {@code CHARACTERS}, the wrong total
 * length is {@code LENGTH}, and letters and digits in the wrong places are {@code STRUCTURE}.
 */
private static ErrorKind lettersThenDigits(String s, int letters, int digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (s.length() != letters + digits) {
        return ErrorKind.LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.substring(0, letters)) && isDigits(s.substring(letters)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("C12345", ErrorKind.LENGTH);
    expect("0123456", ErrorKind.STRUCTURE);
}

// ==== romania-pasaport
private static ErrorKind validateCompact(String s) {
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 6);
}
/**
 * Checks that {@code s} is exactly {@code letters} upper-case letters followed by {@code digits}
 * digits: a non-alphanumeric or lower-case character is {@code CHARACTERS}, the wrong total
 * length is {@code LENGTH}, and letters and digits in the wrong places are {@code STRUCTURE}.
 */
private static ErrorKind lettersThenDigits(String s, int letters, int digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (s.length() != letters + digits) {
        return ErrorKind.LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.substring(0, letters)) && isDigits(s.substring(letters)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("AB12345", ErrorKind.LENGTH);
    expect("0B123456", ErrorKind.STRUCTURE);
}

// ==== slovensko-pas
private static ErrorKind validateCompact(String s) {
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return lettersThenDigits(s, 2, 7);
}
/**
 * Checks that {@code s} is exactly {@code letters} upper-case letters followed by {@code digits}
 * digits: a non-alphanumeric or lower-case character is {@code CHARACTERS}, the wrong total
 * length is {@code LENGTH}, and letters and digits in the wrong places are {@code STRUCTURE}.
 */
private static ErrorKind lettersThenDigits(String s, int letters, int digits) {
    // Reject anything outside digits and upper-case letters first.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The total length is fixed by the layout.
    if (s.length() != letters + digits) {
        return ErrorKind.LENGTH;
    }
    // The prefix must be all letters and the rest all digits.
    return isUpper(s.substring(0, letters)) && isDigits(s.substring(letters)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("AB123456", ErrorKind.LENGTH);
    expect("0B1234567", ErrorKind.STRUCTURE);
}

// ==== lietuva-pasas
private static ErrorKind validateCompact(String s) {
    // Format only: eight digits. No check digit is applied because none is published.
    return checkDigits(s, 8);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567", ErrorKind.LENGTH);
}

// ==== malta-national-identification-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Seven digits plus one suffix letter make eight characters.
    if (s.length() != 8) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    return isDigits(s.substring(0, 7)) && "ABGHLMPZ".indexOf(s.charAt(7)) >= 0 ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("0123456", ErrorKind.LENGTH);
    expect("A123456M", ErrorKind.STRUCTURE);
}

// ==== malta-passport-number
private static ErrorKind validateCompact(String s) {
    // Format only: seven digits. No check digit is applied because none is published.
    return checkDigits(s, 7);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456", ErrorKind.LENGTH);
}

// ==== nederland-paspoort-nummer
private static ErrorKind validateCompact(String s) {
    // Dutch passports and identity cards share one document-number layout.
    return dutchDocumentNumber(s);
}
/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
 * {@code CHARACTERS} or {@code LENGTH}), two letters first, a digit last, and no letter O
 * anywhere (else {@code STRUCTURE}). No check digit is published, so none is applied.
 */
private static ErrorKind dutchDocumentNumber(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The document number is always nine characters.
    if (s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    char last = s.charAt(8);
    boolean shape = isUpper(s.substring(0, 2)) && last >= '0' && last <= '9' && s.indexOf('O') < 0;
    // Any deviation from that layout is a Structure error.
    return shape ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void rejectsTheLetterO() {
    // The letter O is never used in a document number.
    expect("SPOCI2014", ErrorKind.STRUCTURE);
    // The second character must be a letter, not a digit.
    expect("S1ECI2014", ErrorKind.STRUCTURE);
    // The last character must be a digit.
    expect("SPECI201X", ErrorKind.STRUCTURE);
}

@Test
void coversWorkedCases() {
    expect("SPECI201", ErrorKind.LENGTH);
}

// ==== nederland-identiteitskaart-nummer
private static ErrorKind validateCompact(String s) {
    // Identity cards use the same document-number layout as Dutch passports.
    return dutchDocumentNumber(s);
}
/**
 * Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
 * {@code CHARACTERS} or {@code LENGTH}), two letters first, a digit last, and no letter O
 * anywhere (else {@code STRUCTURE}). No check digit is published, so none is applied.
 */
private static ErrorKind dutchDocumentNumber(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // The document number is always nine characters.
    if (s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    char last = s.charAt(8);
    boolean shape = isUpper(s.substring(0, 2)) && last >= '0' && last <= '9' && s.indexOf('O') < 0;
    // Any deviation from that layout is a Structure error.
    return shape ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("IZR12345", ErrorKind.LENGTH);
    expect("0ZR123456", ErrorKind.STRUCTURE);
}

// ==== pilipinas-philhealth-identification-number
private static ErrorKind validateCompact(String s) {
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return checkDigits(s, 12);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("12345678901", ErrorKind.LENGTH);
}

// ==== hanguk-jumin-deungnok-beonho
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), thirteen of them (else Length).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    int century = switch (s.charAt(6)) {
        case '9', '0' -> 1800;
        case '1', '2', '5', '6' -> 1900;
        default -> 2000;
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    if (isCalendarDate(century + field(s.substring(0, 2)), field(s.substring(2, 4)), field(s.substring(4, 6)))) {
        return null;
    }
    return ErrorKind.DATE;
}
// TESTS
@Test
void usesTheCenturyDigit() {
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", null);
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", ErrorKind.DATE);
}

@Test
void coversWorkedCases() {
    expect("800101123456", ErrorKind.LENGTH);
}

// ==== misr-al-raqm-al-qawmi
// Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
// Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
// governorates, and 88 for people born abroad.
private static final int[] GOVERNORATES = {
    1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
    33, 34, 35, 88,
};
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), fourteen of them (else Length).
    ErrorKind shape = checkDigits(s, 14);
    if (shape != null) {
        return shape;
    }
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    int century;
    switch (s.charAt(0)) {
        case '2' -> century = 1900;
        case '3' -> century = 2000;
        default -> {
            return ErrorKind.STRUCTURE;
        }
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)), field(s.substring(5, 7)))) {
        return ErrorKind.DATE;
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    int governorate = field(s.substring(7, 9));
    for (int code : GOVERNORATES) {
        if (code == governorate) {
            return null;
        }
    }
    return ErrorKind.STRUCTURE;
}
// TESTS
@Test
void checksCenturyDateAndGovernorate() {
    // Century digit 1 is not issued.
    expect("19001011234567", ErrorKind.STRUCTURE);
    // 30 February 1990 is not a real date.
    expect("29002301234567", ErrorKind.DATE);
    // Governorate 99 does not exist.
    expect("29001019934567", ErrorKind.STRUCTURE);
}

@Test
void coversWorkedCases() {
    expect("2900101123456", ErrorKind.LENGTH);
}

// ==== viet-nam-can-cuoc-cong-dan
private static ErrorKind validateCompact(String s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, 12);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("00108012345", ErrorKind.LENGTH);
}

// ==== pakistan-computerized-national-identity-card
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), thirteen of them (else Length).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    char first = s.charAt(0);
    return first >= '1' && first <= '7' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("352021234567", ErrorKind.LENGTH);
    expect("0520212345671", ErrorKind.STRUCTURE);
}

// ==== colombia-cedula-de-ciudadania
private static ErrorKind validateCompact(String s) {
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return checkDigits(s, 6, 7, 8, 9, 10);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("10203040500", ErrorKind.LENGTH);
}

// ==== nigeria-national-identification-number
private static ErrorKind validateCompact(String s) {
    // Format only: eleven digits. No check digit is applied because none is published.
    return checkDigits(s, 11);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("1234567890", ErrorKind.LENGTH);
}

// ==== peru-documento-nacional-de-identidad
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (s.length() != 8 && s.length() != 9) {
        return ErrorKind.LENGTH;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!isDigits(s.substring(0, 8))) {
        return ErrorKind.CHARACTERS;
    }
    // Without the optional check character there is nothing more to verify.
    if (s.length() == 8) {
        return null;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    int r = weightedSum(digitsOf(s.substring(0, 8)), new int[] {3, 2, 7, 6, 5, 4, 3, 2}) % 11;
    char check = s.charAt(8);
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if ("65432110987".charAt(r) == check || "KJIHGFEDCBA".charAt(r) == check) {
        return null;
    }
    return ErrorKind.CHECKSUM;
}
// TESTS
@Test
void acceptsWithOrWithoutTheCheckCharacter() {
    // The bare eight-digit number has no check to fail.
    expect("10117410", null);
    // The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", null);
    // A wrong check digit is rejected.
    expect("10117410-3", ErrorKind.CHECKSUM);
}

@Test
void coversWorkedCases() {
    expect("1011741020", ErrorKind.LENGTH);
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
private static ErrorKind validateCompact(String s) {
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; luhnCheckPasses exposes it as an advisory check instead.
    return checkDigits(s, 11);
}
/**
 * True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
 * not a rejection: a few early numbers fail it and are still valid.
 *
 * <pre>{@code
 * boolean passes = luhnCheckPasses("001-1391820-5"); // true
 * }</pre>
 *
 * @param value the cédula, with or without separators
 * @return true when the eleven digits pass the Luhn check
 */
public static boolean luhnCheckPasses(String value) {
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return luhnValid(compact(value));
}
// TESTS
@Test
void luhnIsAdvisory() {
    // A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", null);
    // The advisory check reports the Luhn failure.
    assertFalse(luhnCheckPasses("001-1391820-4"));
    // The documented example passes, while empty or non-digit strings fail.
    assertTrue(luhnCheckPasses("001-1391820-5"));
    assertFalse(luhnCheckPasses(""));
    assertFalse(luhnCheckPasses("001-1391820-A"));
    assertThrows(NullPointerException.class, () -> luhnCheckPasses(null));
}

@Test
void coversWorkedCases() {
    expect("0011391820", ErrorKind.LENGTH);
}

// ==== costa-rica-cedula-de-identidad
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    ErrorKind shape = checkDigits(s, 9, 10);
    if (shape != null) {
        return shape;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    String t = s;
    if (t.length() == 10) {
        if (!t.startsWith("0")) {
            return ErrorKind.STRUCTURE;
        }
        t = t.substring(1);
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return t.startsWith("0") ? ErrorKind.STRUCTURE : null;
}
/**
 * True when {@code c} is white space as Rust's char::is_whitespace defines it (the Unicode
 * White_Space set). This differs from Character.isWhitespace: Rust also counts U+0085 and the
 * no-break spaces, and does not count U+001C to U+001F. Every such character is in the BMP.
 */
private static boolean isRustWhitespace(char c) {
    return (c >= '\t' && c <= '\r') || c == ' ' || c == '\u0085' || c == '\u00a0' || c == '\u1680'
        || (c >= '\u2000' && c <= '\u200a') || c == '\u2028' || c == '\u2029' || c == '\u202f'
        || c == '\u205f' || c == '\u3000';
}
private static String compactUnchecked(String value) {
    // Trim white space as Rust's str::trim does (the Unicode White_Space set).
    int start = 0;
    int end = value.length();
    while (start < end && isRustWhitespace(value.charAt(start))) {
        start++;
    }
    while (end > start && isRustWhitespace(value.charAt(end - 1))) {
        end--;
    }
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
    // (a limit of -1 keeps empty parts, as Rust's split does).
    String[] parts = value.substring(start, end).split("-", -1);
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts.length == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2])
            && parts[0].length() == 1 && parts[1].length() <= 4 && parts[2].length() <= 4) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return parts[0] + "0".repeat(4 - parts[1].length()) + parts[1]
            + "0".repeat(4 - parts[2].length()) + parts[2];
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value);
}
// TESTS
@Test
void readsTheDashedForm() {
    // The dashed form with short parts is zero-padded to nine digits.
    assertEquals("106130584", compact("1-613-584"));
    // That padded form is then accepted.
    expect("1-613-584", null);
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    assertEquals("106130584", compact("\u00a01-613-584\u3000"));
    expect("\u00a01-613-584\u3000", null);
    expect("\u001c1-613-584", ErrorKind.CHARACTERS);
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", null);
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", ErrorKind.STRUCTURE);
}

@Test
void coversWorkedCases() {
    expect("10613058", ErrorKind.LENGTH);
}

// ==== guatemala-codigo-unico-de-identificacion
// Number of municipalities in each of the 22 departments, indexed by department code
// minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
private static final int[] MUNICIPALITIES = {17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17};
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), thirteen of them (else Length).
    ErrorKind shape = checkDigits(s, 13);
    if (shape != null) {
        return shape;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    int department = field(s.substring(9, 11));
    int municipality = field(s.substring(11, 13));
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > MUNICIPALITIES.length) {
        return ErrorKind.STRUCTURE;
    }
    int count = MUNICIPALITIES[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    return municipality >= 1 && municipality <= count ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void checksDepartmentAndMunicipality() {
    // Department 23 does not exist.
    expect("2643138602301", ErrorKind.STRUCTURE);
    // Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", ErrorKind.STRUCTURE);
    // Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", null);
}

@Test
void coversWorkedCases() {
    expect("264313860010", ErrorKind.LENGTH);
}

// ==== mauritius-national-identity-card-number
// The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
// Only the first 17 entries (0-9, A-G) can appear as a check character.
private static final String ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (s.length() != 14) {
        return ErrorKind.LENGTH;
    }
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    char initial = s.charAt(0);
    if (initial < 'A' || initial > 'Z' || !isDigits(s.substring(1, 13))) {
        return ErrorKind.STRUCTURE;
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!isMonthDay(field(s.substring(3, 5)), field(s.substring(1, 3)))) {
        return ErrorKind.DATE;
    }
    // Value of a character: its index in ALPHABET (always found, since s is upper alnum).
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    int sum = 0;
    for (int i = 0; i < 13; i++) {
        sum += ALPHABET.indexOf(s.charAt(i)) * (14 - i);
    }
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    int index = (17 - sum % 17) % 17;
    // The last character (position 13) must be ALPHABET[index], else a Checksum error.
    return ALPHABET.charAt(index) == s.charAt(13) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksDateAndCheckCharacter() {
    // A wrong check character is rejected.
    expect("J0101801234566", ErrorKind.CHECKSUM);
    // Day 32 is not a real day of the month.
    expect("J3201801234565", ErrorKind.DATE);
}

@Test
void coversWorkedCases() {
    expect("J010180123456", ErrorKind.LENGTH);
    expect("00101801234565", ErrorKind.STRUCTURE);
}

// ==== ghana-card-personal-identification-number
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (s.length() < 12 || s.length() > 14) {
        return ErrorKind.LENGTH;
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    return isUpper(s.substring(0, 3)) && isDigits(s.substring(3, s.length() - 1)) ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("00000000000000000000", ErrorKind.LENGTH);
    expect("0HA1234567891", ErrorKind.STRUCTURE);
}

// ==== ityopya-fayda-identification-number
private static ErrorKind validateCompact(String s) {
    // Format only: twelve digits. No check digit is applied because none is published.
    return checkDigits(s, 12);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("12345678901", ErrorKind.LENGTH);
}

// ==== bangladesh-national-identity-card
private static ErrorKind validateCompact(String s) {
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return checkDigits(s, 10, 13, 17);
}
// TESTS
@Test
void coversWorkedCases() {
    expect("123456789", ErrorKind.LENGTH);
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private static ErrorKind validateCompact(String s) {
    // Digits only (else Characters), fourteen of them (else Length).
    ErrorKind shape = checkDigits(s, 14);
    if (shape != null) {
        return shape;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    char first = s.charAt(0);
    return first >= '1' && first <= '6' ? null : ErrorKind.STRUCTURE;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("3123456789012", ErrorKind.LENGTH);
    expect("01234567890123", ErrorKind.STRUCTURE);
}

// ==== sri-lanka-national-identity-card
private static ErrorKind validateCompact(String s) {
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS;
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    int day;
    if (s.length() == 10 && isDigits(s.substring(0, 9)) && (s.charAt(9) == 'V' || s.charAt(9) == 'X')) {
        day = field(s.substring(2, 5));
    } else if (s.length() == 12 && isDigits(s)) {
        day = field(s.substring(4, 7));
    } else if (s.length() == 10 || s.length() == 12) {
        return ErrorKind.STRUCTURE;
    } else {
        return ErrorKind.LENGTH;
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    return (day >= 1 && day <= 366) || (day >= 501 && day <= 866) ? null : ErrorKind.DATE;
}
// TESTS
@Test
void acceptsBothForms() {
    // The twelve-digit form issued since 2016.
    expect("197419202757", null);
    // Day 399 falls between the male and female ranges.
    expect("743992757V", ErrorKind.DATE);
    // The old form must end in V or X.
    expect("742192757Q", ErrorKind.STRUCTURE);
}

@Test
void coversWorkedCases() {
    expect("742192757", ErrorKind.LENGTH);
}
