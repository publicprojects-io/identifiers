// ==== al-jazair-al-raqm-al-tarifi-al-watani
private fun validateCompact(s: String): ErrorKind? {
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return checkDigits(s, 18)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("10900160123456001", ErrorKind.LENGTH)
}

// ==== al-kuwayt-al-raqm-al-madani
private fun validateCompact(s: String): ErrorKind? {
    // A Civil ID number is twelve digits.
    checkDigits(s, 12)?.let { return it }
    val d = digitsOf(s)
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] !in 2..3) {
        return ErrorKind.STRUCTURE
    }
    // Map 2 to 1900 and 3 to 2000.
    val century = 1700 + d[0] * 100
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!isCalendarDate(century + field(s.substring(1, 3)), field(s.substring(3, 5)), field(s.substring(5, 7)))) {
        return ErrorKind.DATE
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    val check = 11 - weightedSum(d, intArrayOf(2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2)) % 11
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return if (check < 10 && check == d[11]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("29001150123", ErrorKind.LENGTH)
    expect("190011501239", ErrorKind.STRUCTURE)
    expect("290013501239", ErrorKind.DATE)
    expect("290011501238", ErrorKind.CHECKSUM)
    expect("290011501247", null)
    expect("000000000027", ErrorKind.STRUCTURE)
}

// ==== al-urdun-al-raqm-al-watani
private fun validateCompact(s: String): ErrorKind? {
    // Format only: ten digits. No check digit is applied because none is published.
    return checkDigits(s, 10)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("957101234", ErrorKind.LENGTH)
}

// ==== angola-bilhete-de-identidade
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Nine digits, two characters and three digits make fourteen.
    if (s.length != 14) {
        return ErrorKind.LENGTH
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    return if (isDigits(s.substring(0, 9)) && isDigits(s.substring(11))) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("000000000LA00", ErrorKind.LENGTH)
    expect("00000000ALA000", ErrorKind.STRUCTURE)
    expect("000000000LA00A", ErrorKind.STRUCTURE)
    expect("12345678901000", null)
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // A FIN is exactly seven characters.
    if (s.length != 7) {
        return ErrorKind.LENGTH
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    return if (s.indexOf('O') >= 0) ErrorKind.STRUCTURE else null
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("5VBK5V", ErrorKind.LENGTH)
    expect("5VBK5VO", ErrorKind.STRUCTURE)
    expect("5VBK5V0", null)
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private fun validateCompact(s: String): ErrorKind? {
    // A VOEN is ten digits.
    checkDigits(s, 10)?.let { return it }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return if (s[9] == '1' || s[9] == '2') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("140005742", ErrorKind.LENGTH)
    expect("1400057423", ErrorKind.STRUCTURE)
    expect("1525855852", null)
}

// ==== bharat-ayushman-bharat-health-account-number
private fun validateCompact(s: String): ErrorKind? {
    // Format only: fourteen digits. No check digit is applied because none is published.
    return checkDigits(s, 14)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("1234567890123", ErrorKind.LENGTH)
}

// ==== bharat-permanent-account-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // A PAN is exactly ten characters.
    if (s.length != 10) {
        return ErrorKind.LENGTH
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(isUpper(s.substring(0, 5)) && isDigits(s.substring(5, 9)) && isUpper(s.substring(9)))) {
        return ErrorKind.STRUCTURE
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return if ("ABCFGHJLPT".indexOf(s[3]) >= 0 && field(s.substring(5, 9)) != 0) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("ABCPE1234", ErrorKind.LENGTH)
    expect("ABCPE12345", ErrorKind.STRUCTURE)
    expect("ABCXE1234F", ErrorKind.STRUCTURE)
    expect("ABCPE0000F", ErrorKind.STRUCTURE)
    expect("ABCCE1234F", null)
}

// ==== kenya-kra-personal-identification-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // A KRA PIN is exactly eleven characters.
    if (s.length != 11) {
        return ErrorKind.LENGTH
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    return if ((s[0] == 'A' || s[0] == 'P') && isDigits(s.substring(1, 10)) && s[10] in 'A'..'Z') {
        null
    } else {
        ErrorKind.STRUCTURE
    }
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("A12345678Z", ErrorKind.LENGTH)
    expect("B123456789Z", ErrorKind.STRUCTURE)
    expect("A1234567890", ErrorKind.STRUCTURE)
    expect("P051234567Q", null)
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private fun validateCompact(s: String): ErrorKind? {
    // A personal identification number (PIN) is fourteen digits.
    checkDigits(s, 14)?.let { return it }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return ErrorKind.STRUCTURE
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return if (isCalendarDate(field(s.substring(5, 9)), field(s.substring(3, 5)), field(s.substring(1, 3)))) {
        null
    } else {
        ErrorKind.DATE
    }
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("2150119901001", ErrorKind.LENGTH)
    expect("01501199010012", ErrorKind.STRUCTURE)
    expect("23002199010012", ErrorKind.DATE)
    expect("12902200050011", null)
}

// ==== libya-al-raqm-al-watani
private fun validateCompact(s: String): ErrorKind? {
    // A national number is twelve digits.
    checkDigits(s, 12)?.let { return it }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return ErrorKind.STRUCTURE
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    return if (field(s.substring(1, 5)) in 1900..2099) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("11980001234", ErrorKind.LENGTH)
    expect("319800012345", ErrorKind.STRUCTURE)
    expect("118800012345", ErrorKind.STRUCTURE)
    expect("220050012345", null)
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
private fun validateCompact(s: String): ErrorKind? {
    // A NUIT is nine digits.
    checkDigits(s, 9)?.let { return it }
    val d = digitsOf(s)
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    val remainder = weightedSum(d, intArrayOf(8, 9, 4, 5, 6, 7, 8, 9)) % 11
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    val check = if (remainder == 10) 1 else remainder
    return if (check == d[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("12345678", ErrorKind.LENGTH)
    expect("123456784", ErrorKind.CHECKSUM)
    expect("401626638", null)
    expect("100000131", null)
    expect("100000130", ErrorKind.CHECKSUM)
}

// ==== mongol-registriin-dugaar
// The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
private const val LETTERS = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ"
// The same letters as Unicode code points, so a character is matched as a code point.
private val LETTER_CODES: IntArray = LETTERS.codePoints().toArray()
/** True when the code point is one of the Mongolian Cyrillic upper-case letters. */
private fun letter(c: Int): Boolean = c in LETTER_CODES
/** True when the code point is an ASCII digit. */
private fun asciiDigit(c: Int): Boolean = c in '0'.code..'9'.code
private fun validateCompact(s: String): ErrorKind? {
    // The value as Unicode code points, the characters Rust counts.
    val chars = s.codePoints().toArray()
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters.
    if (chars.isEmpty() || !chars.all { asciiDigit(it) || letter(it) }) {
        return ErrorKind.CHARACTERS
    }
    // Two letters and eight digits: ten characters (not bytes), else Length.
    if (chars.size != 10) {
        return ErrorKind.LENGTH
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!(letter(chars[0]) && letter(chars[1]) && (2 until 10).all { asciiDigit(chars[it]) })) {
        return ErrorKind.STRUCTURE
    }
    // The eight digits, now ASCII, so string positions are character positions.
    val d = String(chars, 2, 8)
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    val rawMonth = field(d.substring(2, 4))
    val year = if (rawMonth > 20) 2000 + field(d.substring(0, 2)) else 1900 + field(d.substring(0, 2))
    val month = if (rawMonth > 20) rawMonth - 20 else rawMonth
    // The birth date must be a real day, else Date. The control digit is not checked.
    return if (isCalendarDate(year, month, field(d.substring(4, 6)))) null else ErrorKind.DATE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("УБ9001011", ErrorKind.LENGTH)
    expect("У190010112", ErrorKind.STRUCTURE)
    expect("УБ90130112", ErrorKind.DATE)
    expect("ӨҮ02270934", null)
    expect("уб90010112", ErrorKind.CHARACTERS)
    expect("UB90010112", ErrorKind.CHARACTERS)
}

// ==== pilipinas-philsys-card-number
private fun validateCompact(s: String): ErrorKind? {
    // Format only: sixteen digits. No check digit is applied because none is published.
    return checkDigits(s, 16)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123456789012", ErrorKind.LENGTH)
}

// ==== qatar-al-raqm-al-shakhsi
private fun validateCompact(s: String): ErrorKind? {
    // A QID is eleven digits.
    checkDigits(s, 11)?.let { return it }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return if (s[0] == '2' || s[0] == '3') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("2856341234", ErrorKind.LENGTH)
    expect("18563412345", ErrorKind.STRUCTURE)
}

// ==== sakartvelo-piradi-nomeri
private fun validateCompact(s: String): ErrorKind? {
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return checkDigits(s, 11)
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0100101234", ErrorKind.LENGTH)
}

// ==== senegal-carte-d-identite-biometrique-cedeao
private fun validateCompact(s: String): ErrorKind? {
    // A card number is seventeen digits.
    checkDigits(s, 17)?.let { return it }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (!(s[0] == '1' || s[0] == '2')) {
        return ErrorKind.STRUCTURE
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return if (isCalendarDate(field(s.substring(3, 7)), field(s.substring(7, 9)), field(s.substring(9, 11)))) {
        null
    } else {
        ErrorKind.DATE
    }
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("1011980011512345", ErrorKind.LENGTH)
    expect("30119800115123456", ErrorKind.STRUCTURE)
    expect("10119800230123456", ErrorKind.DATE)
    expect("21420000229000011", null)
}

// ==== senegal-numero-d-identification-national
private fun validateCompact(s: String): ErrorKind? {
    // Thirteen digits, or fourteen with the differentiation index.
    checkDigits(s, 13, 14)?.let { return it }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return if (s[0] == '1' || s[0] == '2') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("123419850123", ErrorKind.LENGTH)
    expect("3234198501234", ErrorKind.STRUCTURE)
    expect("22341985012341", null)
}

// ==== uganda-national-identification-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // A NIN is exactly fourteen characters.
    if (s.length != 14) {
        return ErrorKind.LENGTH
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return if (isUpper(s.substring(0, 2)) && isDigits(s.substring(2, 10))) null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("CM90123456ABC", ErrorKind.LENGTH)
    expect("C190123456ABCD", ErrorKind.STRUCTURE)
    expect("CM9012345AABCD", ErrorKind.STRUCTURE)
    expect("CF85012345678X", null)
}

// ==== zambia-national-registration-card-number
private fun validateCompact(s: String): ErrorKind? {
    // A National Registration Card number is nine digits once the slashes are removed.
    checkDigits(s, 9)?.let { return it }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    return if (s[8] in '1'..'3') null else ErrorKind.STRUCTURE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("12345678", ErrorKind.LENGTH)
    expect("123456/78/4", ErrorKind.STRUCTURE)
    expect("479974/11/3", null)
}

// ==== zimbabwe-national-registration-number
// The check letters in order of remainder, 0 to 22.
private const val LETTERS = "ZABCDEFGHJKLMNPQRSTVWXY"
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear once separators are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (s.length !in 11..12) {
        return ErrorKind.LENGTH
    }
    val n = s.length
    val letter = s[n - 3]
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(isDigits(s.substring(0, n - 3)) && letter in 'A'..'Z' && isDigits(s.substring(n - 2)))) {
        return ErrorKind.STRUCTURE
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    return if (LETTERS[modulo(s.substring(0, n - 3), 23)] == letter) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("63123456B7", ErrorKind.LENGTH)
    expect("63123456778", ErrorKind.STRUCTURE)
    expect("63-123456C78", ErrorKind.CHECKSUM)
    expect("70-128273H70", null)
    expect("70-1282730L70", null)
    expect("08-123456S08", null)
}
