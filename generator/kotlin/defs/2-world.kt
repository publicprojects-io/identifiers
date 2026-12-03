// ==== canada-social-insurance-number
private fun validateCompact(s: String): ErrorKind? {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    checkDigits(s, 9)?.let { return it }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksLuhnDigit() {
    expect("046 454 286", null)
    expect("046 454 287", ErrorKind.CHECKSUM)
}

// ==== australia-tax-file-number
private fun validateCompact(s: String): ErrorKind? {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    checkDigits(s, 9)?.let { return it }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (weightedSum(digitsOf(s), intArrayOf(1, 4, 3, 7, 5, 8, 6, 9, 10)) % 11 == 0) {
        return null
    }
    return ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksNineDigitWeights() {
    expect("123 456 782", null)
    expect("123 456 78", ErrorKind.LENGTH)
    expect("123 456 783", ErrorKind.CHECKSUM)
}

// ==== bharat-aadhaar
private fun validateCompact(s: String): ErrorKind? {
    // An Aadhaar number is always twelve digits.
    checkDigits(s, 12)?.let { return it }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.startsWith("0") || s.startsWith("1")) {
        return ErrorKind.STRUCTURE
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return if (verhoeffValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun rejectsALeadingOneAndAWrongCheck() {
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", ErrorKind.STRUCTURE)
    // The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", ErrorKind.CHECKSUM)
}

// ==== chile-rol-unico-nacional
private fun validateCompact(s: String): ErrorKind? {
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    val shape = s.isNotEmpty() &&
        (0 until s.length - 1).all { s[it] in '0'..'9' } &&
        (s[s.length - 1] in '0'..'9' || s[s.length - 1] == 'K')
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape) {
        return ErrorKind.CHARACTERS
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (s.length < 2 || s.length > 9) {
        return ErrorKind.LENGTH
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    val body = digitsOf(s.substring(0, s.length - 1))
    var sum = 0
    for (i in body.indices) {
        sum += body[body.size - 1 - i] * (2 + i % 6)
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    val n = 11 - sum % 11
    val expected = if (n == 11) '0' else if (n == 10) 'K' else '0' + n
    // The computed character must equal the last character as given, else Checksum.
    return if (expected == s[s.length - 1]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksShortBodyAndKOrZeroCheck() {
    expect("1-9", null)
    expect("100008-K", null)
    expect("100002-0", null)
    expect("100008-k", ErrorKind.CHARACTERS)
    expect("12.345.678-0", ErrorKind.CHECKSUM)
}

// ==== uruguay-cedula-de-identidad
private fun validateCompact(s: String): ErrorKind? {
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    checkDigits(s, 7, 8)?.let { return it }
    // The body is everything but the last (check) digit.
    val given = digitsOf(s.substring(0, s.length - 1))
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    val body = IntArray(7)
    given.copyInto(body, 7 - given.size)
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    val check = (10 - weightedSum(body, intArrayOf(2, 9, 8, 7, 6, 3, 4)) % 10) % 10
    // Compare with the last digit as given; a mismatch is Checksum.
    return if (check.toLong() == number(s.substring(s.length - 1))) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksSixAndSevenDigitBodies() {
    expect("1.234.567-2", null)
    expect("123.456-1", null)
    expect("123.456-2", ErrorKind.CHECKSUM)
}

// ==== ecuador-cedula-de-identidad
private fun validateCompact(s: String): ErrorKind? {
    // A cédula is exactly ten digits.
    checkDigits(s, 10)?.let { return it }
    val d = digitsOf(s)
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    val province = field(s.substring(0, 2))
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!(province in 1..24 || province == 30) || d[2] > 5) {
        return ErrorKind.STRUCTURE
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum = 0
    for (i in 0 until 9) {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        val product = d[i] * (if (i % 2 == 0) 2 else 1)
        // Reduce a product of 10 to 18 to its digit sum.
        sum += if (product > 9) product - 9 else product
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return if ((10 - sum % 10) % 10 == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksProvinceAbroadAndPersonDigit() {
    expect("1710034065", null)
    expect("3010034068", null)
    expect("2510034065", ErrorKind.STRUCTURE)
    expect("1760034065", ErrorKind.STRUCTURE)
    expect("1710034066", ErrorKind.CHECKSUM)
}

// ==== argentina-codigo-unico-de-identificacion-laboral
private fun validateCompact(s: String): ErrorKind? {
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    checkDigits(s, 11)?.let { return it }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (s.substring(0, 2) !in listOf("20", "23", "24", "27", "30", "33", "34")) {
        return ErrorKind.STRUCTURE
    }
    val d = digitsOf(s)
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    val n = 11 - weightedSum(d, intArrayOf(5, 4, 3, 2, 7, 6, 5, 4, 3, 2)) % 11
    val check = if (n == 11) 0 else n
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return if (check != 10 && check == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("2012345678", ErrorKind.LENGTH)
    expect("00123456786", ErrorKind.STRUCTURE)
    expect("30123456786", ErrorKind.CHECKSUM)
}

// ==== mexico-clave-unica-de-registro-de-poblacion
private fun validateCompact(s: String): ErrorKind? {
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if (s.isEmpty() || !s.all { it in '0'..'9' || it in 'A'..'Z' || it == 'Ñ' }) {
        return ErrorKind.CHARACTERS
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    if (s.codePointCount(0, s.length) != 18) {
        return ErrorKind.LENGTH
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.indexOf('Ñ') >= 0) {
        return ErrorKind.STRUCTURE
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    val sex = s[10]
    val shape = isUpper(s.substring(0, 4)) &&
        isDigits(s.substring(4, 10)) &&
        (sex == 'H' || sex == 'M' || sex == 'X') &&
        isUpper(s.substring(11, 16)) &&
        isUpperAlnum(s.substring(16, 17)) &&
        isDigits(s.substring(17, 18))
    // A character of the right kind in the wrong place is Structure.
    if (!shape) {
        return ErrorKind.STRUCTURE
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!isMonthDay(field(s.substring(6, 8)), field(s.substring(8, 10)))) {
        return ErrorKind.DATE
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    var sum = 0
    for (i in 0 until 17) {
        sum += curpValue(s[i]) * (18 - i)
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return if ((10 - sum % 10) % 10 == s[17] - '0') null else ErrorKind.CHECKSUM
}

/** The value of a CURP character (a digit or an ASCII upper-case letter) in the checksum alphabet. */
private fun curpValue(c: Char): Int {
    if (c in '0'..'9') {
        return c - '0'
    }
    if (c in 'A'..'N') {
        return c - 'A' + 10
    }
    return c - 'A' + 11
}

private fun compactUnchecked(value: String): String {
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("GODE561231HDFRRN0", ErrorKind.LENGTH)
    expect("0ODE561231HDFRRN00", ErrorKind.STRUCTURE)
    expect("GODE560231HDFRRN00", ErrorKind.DATE)
    expect("AODE561231HDFRRN00", ErrorKind.CHECKSUM)
}

@Test
fun checksSexLetterAndEnye() {
    expect("GODE560229XDFRRN04", null)
    expect("GODE561231\u00d1DFRRN00", ErrorKind.STRUCTURE)
    expect("GODE561231ZDFRRN00", ErrorKind.STRUCTURE)
}

// ==== south-africa-identity-number
private fun validateCompact(s: String): ErrorKind? {
    // A South African ID number is thirteen digits.
    checkDigits(s, 13)?.let { return it }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] != '0' && s[10] != '1') {
        return ErrorKind.STRUCTURE
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("8001015009287", ErrorKind.STRUCTURE)
}

// ==== singapore-national-registration-identity-card
private fun validateCompact(s: String): ErrorKind? {
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.length != 9) {
        return ErrorKind.LENGTH
    }
    val first = s[0]
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    val prefix = first == 'S' || first == 'T' || first == 'F' || first == 'G'
    if (!prefix || !isDigits(s.substring(1, 8)) || !isUpper(s.substring(8, 9))) {
        return ErrorKind.STRUCTURE
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    val offset = if (first == 'T' || first == 'G') 4 else 0
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    val sum = weightedSum(digitsOf(s.substring(1, 8)), intArrayOf(2, 7, 6, 5, 4, 3, 2)) + offset
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    val table = if (first == 'S' || first == 'T') "JZIHGFEDCBA" else "XWUTRQPNMLK"
    // The looked-up letter must equal the ninth character, else Checksum.
    return if (table[sum % 11] == s[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("S1234567", ErrorKind.LENGTH)
    expect("01234567D", ErrorKind.STRUCTURE)
    expect("F1234567D", ErrorKind.CHECKSUM)
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private fun validateCompact(s: String): ErrorKind? {
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // One letter and nine digits: ten characters.
    if (s.length != 10) {
        return ErrorKind.LENGTH
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    val sex = s[1]
    val sexOk = sex == '1' || sex == '2' || sex == '8' || sex == '9'
    if (!isUpper(s.substring(0, 1)) || !sexOk || !isDigits(s.substring(1))) {
        return ErrorKind.STRUCTURE
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    val letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO"
    // The two-digit code for the first letter (its index in that order plus 10).
    val code = maxOf(letters.indexOf(s[0]), 0) + 10
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    val d = digitsOf(s.substring(1))
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    val sum = code / 10 + code % 10 * 9 + weightedSum(d, intArrayOf(8, 7, 6, 5, 4, 3, 2, 1)) + d[8]
    // The total must be a multiple of 10, else Checksum.
    return if (sum % 10 == 0) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0123456789", ErrorKind.STRUCTURE)
    expect("B123456789", ErrorKind.CHECKSUM)
}

// ==== nihon-kojin-bango
private fun validateCompact(s: String): ErrorKind? {
    // An Individual Number (My Number) is twelve digits.
    checkDigits(s, 12)?.let { return it }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    val d = digitsOf(s.substring(0, 11))
    val weights = intArrayOf(2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6)
    var sum = 0
    for (i in 0 until 11) {
        sum += d[10 - i] * weights[i]
    }
    val remainder = sum % 11
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    val check = if (remainder <= 1) 0 else 11 - remainder
    // The twelfth digit must equal the computed check, else Checksum.
    return if (check.toLong() == number(s.substring(11))) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksRemaindersZeroAndOne() {
    expect("1234 5678 9018", null)
    expect("100000000080", null)
    expect("100000000030", null)
    expect("1234 5678 9019", ErrorKind.CHECKSUM)
}

// ==== zhongguo-jumin-shenfenzheng-haoma
private fun validateCompact(s: String): ErrorKind? {
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    val shape = s.isNotEmpty() &&
        (0 until s.length - 1).all { s[it] in '0'..'9' } &&
        (s[s.length - 1] in '0'..'9' || s[s.length - 1] == 'X')
    if (!shape) {
        return ErrorKind.CHARACTERS
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.length != 18) {
        return ErrorKind.LENGTH
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!isCalendarDate(field(s.substring(6, 10)), field(s.substring(10, 12)), field(s.substring(12, 14)))) {
        return ErrorKind.DATE
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    val weights = intArrayOf(7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2)
    // The weighted sum modulo 11 selects the check character.
    val index = weightedSum(digitsOf(s.substring(0, 17)), weights) % 11
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return if ("10X98765432"[index] == s[17]) null else ErrorKind.CHECKSUM
}

private fun compactUnchecked(value: String): String {
    // The number has no separators to strip, so the value is used exactly as given.
    return value
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("01010519491231002X", ErrorKind.CHECKSUM)
}

@Test
fun checksCheckXAndLeapYears() {
    expect("11010519491231002X", null)
    expect("110105200002290021", null)
    expect("11010519000229002X", ErrorKind.DATE)
    expect("11010519491231002x", ErrorKind.CHARACTERS)
    expect("110105491231002", ErrorKind.LENGTH)
}

// ==== yisrael-teudat-zehut
private fun validateCompact(s: String): ErrorKind? {
    // The full nine-digit form, including leading zeros, is required.
    checkDigits(s, 9)?.let { return it }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    val d = digitsOf(s)
    var total = 0
    for (i in d.indices) {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        val product = d[i] * (if (i % 2 == 0) 1 else 2)
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += if (product > 9) product - 9 else product
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return if (total % 10 == 0) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksNineDigitsAndLuhn() {
    expect("000000018", null)
    expect("18", ErrorKind.LENGTH)
    expect("000000019", ErrorKind.CHECKSUM)
}

// ==== iran-kod-e-melli
private fun validateCompact(s: String): ErrorKind? {
    // A national code is ten digits (the first three identify the issuing office).
    checkDigits(s, 10)?.let { return it }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    if (s.all { it == s[0] }) {
        return ErrorKind.STRUCTURE
    }
    val d = digitsOf(s)
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    val check = if (remainder < 2) remainder else 11 - remainder
    // The tenth digit must equal the computed check, else Checksum.
    return if (check == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksRepeatedDigitsAndLowRemainders() {
    expect("0499370899", null)
    expect("0499370090", null)
    expect("0499370041", null)
    expect("1111111111", ErrorKind.STRUCTURE)
    expect("0499370890", ErrorKind.CHECKSUM)
}

// ==== al-imarat-raqm-al-huwiyah
private fun validateCompact(s: String): ErrorKind? {
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    checkDigits(s, 15)?.let { return it }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!s.startsWith("784")) {
        return ErrorKind.STRUCTURE
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("084198012345678", ErrorKind.STRUCTURE)
    expect("784098012345678", ErrorKind.CHECKSUM)
}

// ==== hong-kong-identity-card
private fun validateCompact(s: String): ErrorKind? {
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // The number of leading letters: one for most cards, two for some later series.
    var letters = 0
    while (letters < s.length && s[letters] in 'A'..'Z') {
        letters++
    }
    val last = s[s.length - 1]
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    val shape = letters in 1..2 &&
        s.length == letters + 7 &&
        isDigits(s.substring(letters, letters + 6)) &&
        (last in '0'..'9' || last == 'A')
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape) {
        return if (s.length in 8..9) ErrorKind.STRUCTURE else ErrorKind.LENGTH
    }
    // Letter values: A is 10 through Z at 35.
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. The character at index
    // letters - 1 is the last letter.
    val values = IntArray(8)
    values[0] = if (letters == 1) 36 else s[0] - 'A' + 10
    values[1] = s[letters - 1] - 'A' + 10
    // Then the six digits, giving eight values in all.
    digitsOf(s.substring(letters, letters + 6)).copyInto(values, 2)
    // The eight values are weighted 9 down to 2 from the left.
    val sum = weightedSum(values, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2))
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    val n = 11 - sum % 11
    val expected = if (n == 11) '0' else if (n == 10) 'A' else '0' + n
    // The computed character must equal the last character, else Checksum.
    return if (expected == last) null else ErrorKind.CHECKSUM
}

private fun compactUnchecked(value: String): String {
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return stripSeparators(value).replace("(", "").replace(")", "")
}
// TESTS
@Test
fun checksOneAndTwoLetterPrefixes() {
    expect("A123456(3)", null)
    expect("AB123402(A)", null)
    expect("A123404(0)", null)
    expect("ABC12345(6)", ErrorKind.STRUCTURE)
    expect("A123456(B)", ErrorKind.STRUCTURE)
    expect("A123456(4)", ErrorKind.CHECKSUM)
}

// ==== prathet-thai-lek-prajam-tua-prachachon
private fun validateCompact(s: String): ErrorKind? {
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    checkDigits(s, 13)?.let { return it }
    val d = digitsOf(s)
    // The first twelve digits are weighted 13 down to 2 from the left.
    val sum = weightedSum(d, intArrayOf(13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2))
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return if ((11 - sum % 11) % 10 == d[12]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0101700203514", ErrorKind.CHECKSUM)
}

// ==== australia-individual-healthcare-identifier
private fun validateCompact(s: String): ErrorKind? {
    // An IHI is sixteen digits, in the same format as a card number.
    checkDigits(s, 16)?.let { return it }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.startsWith("800360")) {
        return ErrorKind.STRUCTURE
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("800360876543210", ErrorKind.LENGTH)
    expect("0003608765432109", ErrorKind.STRUCTURE)
    expect("8003600765432109", ErrorKind.CHECKSUM)
}

// ==== united-states-social-security-number
private fun validateCompact(s: String): ErrorKind? {
    // An SSN is nine digits.
    checkDigits(s, 9)?.let { return it }
    // Digits 1-3 are the area number.
    val area = field(s.substring(0, 3))
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s.substring(3, 5) == "00" || s.substring(5) == "0000") {
        return ErrorKind.STRUCTURE
    }
    return null
}
// TESTS
@Test
fun checksExcludedAreaGroupAndSerial() {
    expect("123-45-6789", null)
    expect("000-45-6789", ErrorKind.STRUCTURE)
    expect("666-45-6789", ErrorKind.STRUCTURE)
    expect("900-45-6789", ErrorKind.STRUCTURE)
    expect("123-00-6789", ErrorKind.STRUCTURE)
    expect("123-45-0000", ErrorKind.STRUCTURE)
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
private fun validateCompact(s: String): ErrorKind? {
    // An IIN is twelve digits.
    checkDigits(s, 12)?.let { return it }
    val d = digitsOf(s)
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6) {
        return ErrorKind.STRUCTURE
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    val century = 1800 + (d[6] - 1) / 2 * 100
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!isCalendarDate(century + field(s.substring(0, 2)), field(s.substring(2, 4)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    var check = weightedSum(d, intArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11)) % 11
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10) {
        check = weightedSum(d, intArrayOf(3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2)) % 11
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return if (check != 10 && check == d[11]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("050101300016", ErrorKind.CHECKSUM)
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private fun validateCompact(s: String): ErrorKind? {
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    checkDigits(s, 10)?.let { return it }
    // Kotlin Ints are signed, so the negative first weight needs no special type.
    val d = digitsOf(s)
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    val sum = weightedSum(d, intArrayOf(-1, 5, 7, 9, 4, 6, 10, 5, 7))
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return if (sum.mod(11) % 10 == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("300632185", ErrorKind.LENGTH)
    expect("0006321856", ErrorKind.CHECKSUM)
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
private fun validateCompact(s: String): ErrorKind? {
    // Both the national ID and the iqama are ten digits.
    checkDigits(s, 10)?.let { return it }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (!s.startsWith("1") && !s.startsWith("2")) {
        return ErrorKind.STRUCTURE
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0000000008", ErrorKind.STRUCTURE)
    expect("2000000008", ErrorKind.CHECKSUM)
}

// ==== malaysia-kad-pengenalan
private fun validateCompact(s: String): ErrorKind? {
    // A MyKad number is twelve digits.
    checkDigits(s, 12)?.let { return it }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return if (isMonthDay(field(s.substring(2, 4)), field(s.substring(4, 6)))) null else ErrorKind.DATE
}
// TESTS
@Test
fun checksMonthDayAndLeapDay() {
    expect("800101-14-5678", null)
    expect("990229-14-5678", null)
    expect("800230-14-5678", ErrorKind.DATE)
}

// ==== indonesia-nomor-induk-kependudukan
private fun validateCompact(s: String): ErrorKind? {
    // A NIK is sixteen digits.
    checkDigits(s, 16)?.let { return it }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.startsWith("00")) {
        return ErrorKind.STRUCTURE
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    var day = field(s.substring(6, 8))
    if (day > 40) {
        day -= 40
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return if (isMonthDay(field(s.substring(8, 10)), day)) null else ErrorKind.DATE
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0071014501800001", ErrorKind.STRUCTURE)
}
