// ==== nhs-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits are allowed (else CHARACTERS), and exactly ten of them (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    val d = digitsOf(s)
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    val check = if (remainder == 0) 0 else 11 - remainder
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report CHECKSUM.
    if (check == 10 || check != d[9]) {
        return ErrorKind.CHECKSUM
    }
    // All rules passed.
    return null
}
// TESTS
@Test
fun checksModulus11AndUnissuedTen() {
    expect("9434765080", null)
    expect("9434765030", ErrorKind.CHECKSUM)
    expect("9434765918", ErrorKind.CHECKSUM)
}

// ==== alba-community-health-index
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten of them (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as DATE.
    if (!isMonthDay(field(s.substring(2, 4)), field(s.substring(0, 2)))) {
        return ErrorKind.DATE
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    val d = digitsOf(s)
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    val remainder = weightedSum(d, intArrayOf(10, 9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // 11 minus the remainder, with 11 written as 0.
    val check = if (remainder == 0) 0 else 11 - remainder
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are CHECKSUM.
    if (check == 10 || check != d[9]) {
        return ErrorKind.CHECKSUM
    }
    // Date and check digit are both valid.
    return null
}
// TESTS
@Test
fun rejectsWrongCheckAndBadDate() {
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", ErrorKind.CHECKSUM)
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", ErrorKind.DATE)
    // Nine digits is one short of the required ten.
    expect("010101001", ErrorKind.LENGTH)
}

// ==== belgique-numero-de-registre-national
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    val month = field(s.substring(2, 4))
    val day = field(s.substring(4, 6))
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a DATE error.
    if (month > 12 && month !in 20..32 && month !in 40..52) {
        return ErrorKind.DATE
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31) {
        return ErrorKind.DATE
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a STRUCTURE error rather than a date or checksum problem.
    if (field(s.substring(6, 9)) == 0) {
        return ErrorKind.STRUCTURE
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    val check = number(s.substring(9))
    val base = number(s.substring(0, 9))
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a CHECKSUM error.
    if (check == expectedCheck(base) || check == expectedCheck(2_000_000_000L + base)) {
        return null
    }
    return ErrorKind.CHECKSUM
}
/** The check is 97 minus the protected number modulo 97, so it runs from 01 to 97. */
private fun expectedCheck(n: Long): Long = 97 - (n % 97)
// TESTS
@Test
fun coversWorkedCases() {
    expect("20.01.01-001.37", null)
}

@Test
fun checksCenturyBisMonthsAndSerial() {
    expect("00.01.01-001.05", null)
    expect("85.27.30-033.71", null)
    expect("85.47.30-033.17", null)
    expect("85.00.00-001.38", null)
    expect("85.13.01-001.00", ErrorKind.DATE)
    expect("85.07.30-000.61", ErrorKind.STRUCTURE)
    expect("85.07.30-033.29", ErrorKind.CHECKSUM)
}

// ==== sverige-personnummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), ten or twelve of them (else LENGTH).
    checkDigits(s, 10, 12)?.let { return it }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    val ten = if (s.length == 12) s.substring(2) else s
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    val mm = field(ten.substring(2, 4))
    var dd = field(ten.substring(4, 6))
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60) {
        dd -= 60
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    val dateOk = if (s.length == 12) {
        isCalendarDate(field(s.substring(0, 4)), mm, dd)
    } else {
        mm in 1..12 && dd in 1..31
    }
    // An impossible date is reported as DATE.
    if (!dateOk) {
        return ErrorKind.DATE
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return if (luhnValid(ten)) null else ErrorKind.CHECKSUM
}
/** Separators and "+" removed; see [compact]. */
private fun compactUnchecked(value: String): String {
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return stripSeparators(value).replace("+", "")
}
// TESTS
@Test
fun checksPlusCoordinationAndLeapYears() {
    expect("811218+9876", null)
    expect("811278-9873", null)
    expect("20000229-2399", null)
    expect("19000229-2399", ErrorKind.DATE)
    expect("19811218-9877", ErrorKind.CHECKSUM)
}

// ==== polska-pesel
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    val d = digitsOf(s)
    // Positions 1-2 are the year within the century.
    val yy = field(s.substring(0, 2))
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    val monthField = field(s.substring(2, 4))
    // Positions 5-6 are the day.
    val dd = field(s.substring(4, 6))
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a DATE error.
    val century = when (monthField / 20) {
        0 -> 1900
        1 -> 2000
        2 -> 2100
        3 -> 2200
        4 -> 1800
        else -> return ErrorKind.DATE
    }
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise DATE.
    if (!isCalendarDate(century + yy, monthField % 20, dd)) {
        return ErrorKind.DATE
    }
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    val check = (10 - weightedSum(d, intArrayOf(1, 3, 7, 9, 1, 3, 7, 9, 1, 3)) % 10) % 10
    // The eleventh digit must equal it; otherwise CHECKSUM.
    return if (check == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksCenturyOffsetsAndLeapYears() {
    expect("99810100006", null)
    expect("00222900009", null)
    expect("00610100006", null)
    expect("00422900009", ErrorKind.DATE)
    expect("44051401358", ErrorKind.CHECKSUM)
}

// ==== schweiz-ahv-nummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    checkDigits(s, 13)?.let { return it }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (STRUCTURE).
    if (!s.startsWith("756")) {
        return ErrorKind.STRUCTURE
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    val d = digitsOf(s)
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    var sum = 0
    for (i in 0 until 12) {
        sum += d[i] * (if (i % 2 == 0) 1 else 3)
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is CHECKSUM.
    return if ((10 - sum % 10) % 10 == d[12]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksCountryPrefixAndEan13() {
    expect("756.9217.0706.00", null)
    expect("755.9217.0769.85", ErrorKind.STRUCTURE)
    expect("756.9217.0769.84", ErrorKind.CHECKSUM)
}

// ==== france-numero-d-identification-au-repertoire
private fun validateCompact(s: String): ErrorKind? {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a CHARACTERS error.
    if (s.isEmpty()) {
        return ErrorKind.CHARACTERS
    }
    for (c in s) {
        if (!(c in '0'..'9' || c == 'A' || c == 'B')) {
            return ErrorKind.CHARACTERS
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (s.length != 15) {
        return ErrorKind.LENGTH
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    val department = s.substring(5, 7)
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a STRUCTURE error.
    if (!isDigits(s.substring(0, 5)) ||
        !(isDigits(department) || department == "2A" || department == "2B") ||
        !isDigits(s.substring(7))
    ) {
        return ErrorKind.STRUCTURE
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    val body = s.substring(0, 13).replace("2A", "19").replace("2B", "18")
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is CHECKSUM.
    return if ((97 - modulo(body, 97)).toLong() == number(s.substring(13))) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("A55081416802538", ErrorKind.STRUCTURE)
    expect("055081416802538", ErrorKind.CHECKSUM)
}

// ==== turkiye-tc-kimlik-numarasi
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Numbers are never issued with a leading zero (STRUCTURE).
    if (s.startsWith("0")) {
        return ErrorKind.STRUCTURE
    }
    // Signed digit values, because the first check subtracts and can go negative (Kotlin Ints
    // are signed already).
    val d = digitsOf(s)
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    val odd = d[0] + d[2] + d[4] + d[6] + d[8]
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    val even = d[1] + d[3] + d[5] + d[7]
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The floor modulo keeps the result in 0..10 even when the difference is negative.
    if (Math.floorMod(odd * 7 - even, 10) != d[9]) {
        return ErrorKind.CHECKSUM
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    var sum = 0
    for (i in 0 until 10) {
        sum += d[i]
    }
    return if (sum % 10 == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("00000000146", ErrorKind.STRUCTURE)
    expect("20000000146", ErrorKind.CHECKSUM)
}

// ==== bulgaria-edinen-grazhdanski-nomer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    val d = digitsOf(s)
    // Positions 1-2 are the year within the century.
    val yy = field(s.substring(0, 2))
    // Positions 3-4 are the month plus a century offset.
    val monthField = field(s.substring(2, 4))
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    val century: Int
    val month: Int
    if (monthField > 40) {
        century = 2000
        month = monthField - 40
    } else if (monthField > 20) {
        century = 1800
        month = monthField - 20
    } else {
        century = 1900
        month = monthField
    }
    // Positions 5-6 are the day; the full date must exist in that year (else DATE).
    if (!isCalendarDate(century + yy, month, field(s.substring(4, 6)))) {
        return ErrorKind.DATE
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    val check = weightedSum(d, intArrayOf(2, 4, 8, 5, 10, 9, 7, 3, 6)) % 11 % 10
    // The tenth digit must match; otherwise CHECKSUM.
    return if (check == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksCenturyMonthsAndRemainderTen() {
    expect("9921010012", null)
    expect("0042290016", null)
    expect("7501010010", null)
    expect("0022290016", ErrorKind.DATE)
    expect("7523169264", ErrorKind.CHECKSUM)
}

// ==== norge-fodselsnummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    val d = digitsOf(s)
    // Positions 1-2 are the day and 3-4 the month of birth.
    var day = field(s.substring(0, 2))
    var month = field(s.substring(2, 4))
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40) {
        day -= 40
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40) {
        month -= 40
    }
    // Positions 5-6 are the year within the century.
    val yy = field(s.substring(4, 6))
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    val serial = field(s.substring(6, 9))
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as DATE.
    val century = when {
        serial < 500 -> 1900
        serial < 750 && yy >= 54 -> 1800
        serial >= 900 && yy >= 40 -> 1900
        yy < 40 -> 2000
        else -> return ErrorKind.DATE
    }
    // The resulting full date must exist, leap years included (else DATE).
    if (!isCalendarDate(century + yy, month, day)) {
        return ErrorKind.DATE
    }
    // The first check digit (position 10) covers the nine date and individual digits.
    val k1 = modulus11Check(d, intArrayOf(3, 7, 6, 1, 8, 9, 4, 5, 2))
    // The second check digit (position 11) covers those nine plus the first check digit.
    val k2 = modulus11Check(d, intArrayOf(5, 4, 3, 2, 7, 6, 5, 4, 3, 2))
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (CHECKSUM).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10) {
        return null
    }
    return ErrorKind.CHECKSUM
}
/**
 * Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is written as
 * 0. A result of 10 is kept as 10 so it can be rejected by the caller.
 */
private fun modulus11Check(d: IntArray, weights: IntArray): Int {
    val n = 11 - weightedSum(d, weights) % 11
    return if (n == 11) 0 else n
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("81010750160", ErrorKind.DATE)
    expect("11010750160", ErrorKind.CHECKSUM)
}

// ==== eesti-isikukood
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    val d = digitsOf(s)
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is STRUCTURE.
    if (d[0] < 1 || d[0] > 8) {
        return ErrorKind.STRUCTURE
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    val century = 1800 + (d[0] - 1) / 2 * 100
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else DATE).
    if (!isCalendarDate(
            century + field(s.substring(1, 3)),
            field(s.substring(3, 5)),
            field(s.substring(5, 7)),
        )
    ) {
        return ErrorKind.DATE
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return if (balticCheck(d) == d[10]) null else ErrorKind.CHECKSUM
}
/**
 * The Estonian and Lithuanian check digit over the first ten digits of [d]: the weighted sum
 * with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single digit), a
 * second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the check is 0.
 */
private fun balticCheck(d: IntArray): Int {
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    var check = weightedSum(d, intArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 1)) % 11
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (check == 10) {
        check = weightedSum(d, intArrayOf(3, 4, 5, 6, 7, 8, 9, 1, 2, 3)) % 11
        // If the second pass also gives 10, the check digit is defined as 0.
        if (check == 10) {
            check = 0
        }
    }
    // The resulting single digit, 0 to 9.
    return check
}
// TESTS
@Test
fun checksTwoPassModulus11AndCentury() {
    expect("50002290013", null)
    expect("37605030064", null)
    expect("30001010060", null)
    expect("97605030299", ErrorKind.STRUCTURE)
    expect("10002290013", ErrorKind.DATE)
    expect("37605030290", ErrorKind.CHECKSUM)
}

// ==== rodne-cislo
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS); nine (old format) or ten (with check digit), else LENGTH.
    checkDigits(s, 9, 10)?.let { return it }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    val yy = field(s.substring(0, 2))
    var month = field(s.substring(2, 4))
    val day = field(s.substring(4, 6))
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (STRUCTURE).
    if (s.length == 9 && yy >= 54) {
        return ErrorKind.STRUCTURE
    }
    // Women have 50 added to the month; remove it.
    if (month > 50) {
        month -= 50
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20) {
        month -= 20
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    val year = if (s.length == 10 && yy < 54) 2000 + yy else 1900 + yy
    // The full date must exist in that year (else DATE).
    if (!isCalendarDate(year, month, day)) {
        return ErrorKind.DATE
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.length == 9) {
        return null
    }
    // Positions 1-9 and the check digit in position 10.
    val first9 = number(s.substring(0, 9))
    val check = number(s.substring(9))
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a CHECKSUM error.
    if (number(s) % 11 == 0L || (first9 % 11 == 10L && check == 0L)) {
        return null
    }
    return ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksNineDigitOverflowMonthAndMod11() {
    expect("530101/123", null)
    expect("540101/123", ErrorKind.STRUCTURE)
    expect("047101/0012", null)
    expect("800101/0040", null)
    expect("010229/0016", ErrorKind.DATE)
    expect("736028/5164", ErrorKind.CHECKSUM)
}

// ==== magyarorszag-taj-szam
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    checkDigits(s, 9)?.let { return it }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    val d = digitsOf(s)
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise CHECKSUM.
    return if (weightedSum(d, intArrayOf(3, 7, 3, 7, 3, 7, 3, 7)) % 10 == d[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksAlternatingThreeSevenWeights() {
    expect("111 111 110", null)
    expect("123 456 788", null)
    expect("111 111 111", ErrorKind.CHECKSUM)
}

// ==== rossiya-snils
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    val sum = weightedSum(digitsOf(s), intArrayOf(9, 8, 7, 6, 5, 4, 3, 2, 1))
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    val check = when {
        sum < 100 -> sum
        sum % 101 == 100 -> 0
        else -> sum % 101
    }
    // Positions 10-11 read as a two-digit number must match; otherwise CHECKSUM.
    return if (check.toLong() == number(s.substring(9))) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksHundredAndHundredOneThresholds() {
    expect("112-233-445 95", null)
    expect("22222207800", null)
    expect("22222207900", null)
    expect("99999999093", null)
    expect("22222207801", ErrorKind.CHECKSUM)
}

// ==== suomi-henkilotunnus
private fun validateCompact(s: String): ErrorKind? {
    // Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    // sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    // digits (individual number); position 11 a digit or upper-case check character.
    val shape = isAscii(s) &&
        s.length == 11 &&
        isDigits(s.substring(0, 6)) &&
        isCenturySign(s[6]) &&
        isDigits(s.substring(7, 10)) &&
        (s[10] in '0'..'9' || s[10] in 'A'..'Z')
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as CHARACTERS; any other length is LENGTH.
    if (!shape) {
        return if (s.codePointCount(0, s.length) == 11) ErrorKind.CHARACTERS else ErrorKind.LENGTH
    }
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    val sign = s[6]
    val century = if (sign == '+') 1800 else if (sign in 'A'..'F') 2000 else 1900
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else DATE).
    if (!isCalendarDate(
            century + field(s.substring(4, 6)),
            field(s.substring(2, 4)),
            field(s.substring(0, 2)),
        )
    ) {
        return ErrorKind.DATE
    }
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (STRUCTURE).
    val serial = field(s.substring(7, 10))
    if (serial < 2 || serial > 899) {
        return ErrorKind.STRUCTURE
    }
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    val n = number(s.substring(0, 6) + s.substring(7, 10))
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    val table = "0123456789ABCDEFHJKLMNPRSTUVWXY"
    // The remainder modulo 31 picks the character (it is always below 31).
    val index = (n % 31).toInt()
    // Position 11 must be that character; otherwise CHECKSUM.
    return if (table[index] == s[10]) null else ErrorKind.CHECKSUM
}
/** True when every character of [s] is ASCII (the empty string included). */
private fun isAscii(s: String): Boolean = s.all { it.code <= 0x7f }
/** True for a century sign: +, -, A to F, or U to Y. */
private fun isCenturySign(c: Char): Boolean = c == '+' || c == '-' || c in 'A'..'F' || c in 'U'..'Y'
/** Spaces removed; see [compact]. */
private fun compactUnchecked(value: String): String {
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    return value.replace(" ", "")
}
// TESTS
@Test
fun coversProseExample() {
    expect("311280-888Y", null)
}

@Test
fun checksCenturySignsSerialAndLeapYear() {
    expect("131052+308T", null)
    expect("131052U308T", null)
    expect("290200A002C", null)
    expect("290200+002C", ErrorKind.DATE)
    expect("131052-001B", ErrorKind.STRUCTURE)
    expect("131052-900T", ErrorKind.STRUCTURE)
    expect("131052-308A", ErrorKind.CHECKSUM)
}

// ==== italia-codice-fiscale
// Omocodia: when two people would get the same code, digits are replaced (from the right)
// by these letters, L standing for 0, M for 1, ... V for 9.
private const val OMOCODIA = "LMNPQRSTUV"
// Month letters: A January, B February, C March, D April, E May, H June, L July,
// M August, P September, R October, S November, T December.
private const val MONTHS = "ABCDEHLMPRST"
// Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
// value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
// letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
// fixed by the decree that defines the code. Even positions use the plain value.
private val ODD = intArrayOf(
    1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
)
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Always sixteen characters (else LENGTH).
    if (s.length != 16) {
        return ErrorKind.LENGTH
    }
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a STRUCTURE error.
    val shape = isUpper(s.substring(0, 6)) &&
        numeric(s[6]) &&
        numeric(s[7]) &&
        isUpperChar(s[8]) &&
        numeric(s[9]) &&
        numeric(s[10]) &&
        isUpperChar(s[11]) &&
        numeric(s[12]) &&
        numeric(s[13]) &&
        numeric(s[14]) &&
        isUpperChar(s[15])
    if (!shape) {
        return ErrorKind.STRUCTURE
    }
    // Position 9 must be one of the twelve month letters; any other letter is DATE.
    val month = MONTHS.indexOf(s[8])
    if (month < 0) {
        return ErrorKind.DATE
    }
    // Positions 10-11 are the day of birth.
    var day = digit(s[9]) * 10 + digit(s[10])
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40) {
        day -= 40
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else DATE).
    if (!isMonthDay(month + 1, day)) {
        return ErrorKind.DATE
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the ODD table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    var sum = 0
    for (i in 0 until 15) {
        val c = s[i]
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        val value = if (c in '0'..'9') c - '0' else c - 'A'
        sum += if (i % 2 == 0) ODD[value] else value
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return if (s[15] - 'A' == sum % 26) null else ErrorKind.CHECKSUM
}
/** True for an ASCII upper-case letter. */
private fun isUpperChar(c: Char): Boolean = c in 'A'..'Z'
/** A "numeric" position holds a digit or, after omocodia, its replacement letter. */
private fun numeric(c: Char): Boolean = c in '0'..'9' || OMOCODIA.indexOf(c) >= 0
/** Read a numeric position back as its digit, undoing any omocodia replacement. */
private fun digit(c: Char): Int {
    val i = OMOCODIA.indexOf(c)
    return if (i >= 0) i else c - '0'
}
/** Spaces removed; see [compact]. */
private fun compactUnchecked(value: String): String {
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.replace(" ", "")
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("RSSMRA62B25E205I", null)
    expect("RSSMRA62B25E205Y", ErrorKind.CHECKSUM)
}

@Test
fun checksFemaleDayAndOmocodia() {
    expect("RSSMRA85T50A562W", null)
    expect("RSSMRA85T10A56NH", null)
    expect("RSSMRA85G10A562S", ErrorKind.DATE)
    expect("RSSMRA85B70A562S", ErrorKind.DATE)
    expect("RSSMRA85T101562S", ErrorKind.STRUCTURE)
}

// ==== portugal-numero-de-identificacao-fiscal
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    checkDigits(s, 9)?.let { return it }
    // Digit values: d[0..8] the number, d[8] the check digit.
    val d = digitsOf(s)
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    val check = 11 - weightedSum(d, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2)) % 11
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise CHECKSUM.
    return if ((if (check >= 10) 0 else check) == d[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksTenAndElevenMapToZero() {
    expect("123456789", null)
    expect("200000080", null)
    expect("200000020", null)
    expect("123456780", ErrorKind.CHECKSUM)
}

// ==== latvija-personas-kods
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (s.startsWith("32")) {
        return null
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    val d = digitsOf(s)
    // Position 7 is the century: 0, 1 or 2. Anything higher is STRUCTURE.
    if (d[6] > 2) {
        return ErrorKind.STRUCTURE
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    val century = 1800 + d[6] * 100
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else DATE).
    if (!isCalendarDate(
            century + field(s.substring(4, 6)),
            field(s.substring(2, 4)),
            field(s.substring(0, 2)),
        )
    ) {
        return ErrorKind.DATE
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    val sum = weightedSum(d, intArrayOf(1, 6, 3, 7, 9, 10, 5, 8, 4, 2))
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the floor modulo is just
    // safe.
    val check = Math.floorMod(1101 - sum, 11) % 10
    // The eleventh digit must match; otherwise CHECKSUM.
    return if (check == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksModernPrefixAndLegacyCentury() {
    expect("32009999999", null)
    expect("290200-20017", null)
    expect("290200-00017", ErrorKind.DATE)
    expect("161175-39997", ErrorKind.STRUCTURE)
    expect("161175-19998", ErrorKind.CHECKSUM)
}

// ==== lietuva-asmens-kodas
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    val d = digitsOf(s)
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (STRUCTURE).
    if (d[0] < 1 || d[0] > 6) {
        return ErrorKind.STRUCTURE
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    val century = 1800 + (d[0] - 1) / 2 * 100
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else DATE).
    if (!isCalendarDate(
            century + field(s.substring(1, 3)),
            field(s.substring(3, 5)),
            field(s.substring(5, 7)),
        )
    ) {
        return ErrorKind.DATE
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    var check = weightedSum(d, intArrayOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 1)) % 11
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10) {
        check = weightedSum(d, intArrayOf(3, 4, 5, 6, 7, 8, 9, 1, 2, 3)) % 11
        // If that is 10 as well, the check digit is 0.
        if (check == 10) {
            check = 0
        }
    }
    // The eleventh digit must match; otherwise CHECKSUM.
    return if (check == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("03309240064", ErrorKind.STRUCTURE)
    expect("33319240064", ErrorKind.DATE)
    expect("13309240064", ErrorKind.CHECKSUM)
}

// ==== hrvatska-osobni-identifikacijski-broj
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly eleven (else LENGTH).
    checkDigits(s, 11)?.let { return it }
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    val d = digitsOf(s)
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    var a = 10
    for (i in 0 until 10) {
        // Add the digit modulo 10.
        a = (a + d[i]) % 10
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if (a == 0) {
            a = 10
        }
        // Double modulo 11.
        a = a * 2 % 11
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    val check = if (11 - a == 10) 0 else 11 - a
    // The eleventh digit must match; otherwise CHECKSUM.
    return if (check == d[10]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksIso7064Mod1110() {
    expect("69435151530", null)
    expect("10000000000", null)
    expect("69435151531", ErrorKind.CHECKSUM)
}

// ==== slovenija-emso
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    checkDigits(s, 13)?.let { return it }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    val d = digitsOf(s)
    // Positions 5-7 are the last three digits of the year of birth.
    val yyy = field(s.substring(4, 7))
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    val year = if (yyy < 100) 2000 + yyy else 1000 + yyy
    // Positions 3-4 month and 1-2 day; the full date must exist (else DATE).
    if (!isCalendarDate(year, field(s.substring(2, 4)), field(s.substring(0, 2)))) {
        return ErrorKind.DATE
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    val n = 11 - weightedSum(d, intArrayOf(7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2)) % 11
    val check = if (n == 11) 0 else n
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are CHECKSUM.
    return if (check != 10 && check == d[12]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksMillenniumYearAndUnissuedTen() {
    expect("2902000500004", null)
    expect("0101006500030", null)
    expect("0101006500090", ErrorKind.CHECKSUM)
    expect("2902900500004", ErrorKind.DATE)
}

// ==== romania-cod-numeric-personal
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    checkDigits(s, 13)?.let { return it }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    val d = digitsOf(s)
    // The first digit is 1-9; 0 is never used (STRUCTURE).
    if (d[0] == 0) {
        return ErrorKind.STRUCTURE
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is STRUCTURE.
    val county = field(s.substring(7, 9))
    if (!(county in 1..46 || county == 51 || county == 52)) {
        return ErrorKind.STRUCTURE
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    val month = field(s.substring(3, 5))
    val day = field(s.substring(5, 7))
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded (0 here).
    val century = when (d[0]) {
        1, 2 -> 1900
        3, 4 -> 1800
        5, 6 -> 2000
        else -> 0
    }
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    val dateOk = if (century != 0) {
        isCalendarDate(century + field(s.substring(1, 3)), month, day)
    } else {
        isMonthDay(month, day)
    }
    // An impossible date is reported as DATE.
    if (!dateOk) {
        return ErrorKind.DATE
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    val remainder = weightedSum(d, intArrayOf(2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9)) % 11
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else CHECKSUM).
    return if ((if (remainder == 10) 1 else remainder) == d[12]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksCountiesForeignersAndRemainderTen() {
    expect("5000229510010", null)
    expect("7990229010012", null)
    expect("1800101010041", null)
    expect("0800101221144", ErrorKind.STRUCTURE)
    expect("1800101471144", ErrorKind.STRUCTURE)
    expect("3000229010010", ErrorKind.DATE)
    expect("1800101221145", ErrorKind.CHECKSUM)
}

// ==== osterreich-sozialversicherungsnummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    val d = digitsOf(s)
    // Serial numbers never start with 0 (STRUCTURE).
    if (d[0] == 0) {
        return ErrorKind.STRUCTURE
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else DATE).
    if (!isMonthDay(field(s.substring(6, 8)), field(s.substring(4, 6)))) {
        return ErrorKind.DATE
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    val remainder = weightedSum(d, intArrayOf(3, 7, 9, 0, 5, 8, 4, 2, 1, 6)) % 11
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are CHECKSUM.
    return if (remainder != 10 && remainder == d[3]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0237010180", ErrorKind.STRUCTURE)
}

// ==== island-kennitala
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    val d = digitsOf(s)
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (STRUCTURE).
    val century = when (d[9]) {
        8 -> 1800
        9 -> 1900
        0 -> 2000
        else -> return ErrorKind.STRUCTURE
    }
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    var day = field(s.substring(0, 2))
    // Remove the organisation offset to get the real day.
    if (day > 40) {
        day -= 40
    }
    // Positions 5-6 year and 3-4 month; the full date must exist (else DATE).
    if (!isCalendarDate(century + field(s.substring(4, 6)), field(s.substring(2, 4)), day)) {
        return ErrorKind.DATE
    }
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    val n = 11 - weightedSum(d, intArrayOf(3, 2, 7, 6, 5, 4, 3, 2)) % 11
    val check = if (n == 11) 0 else n
    // A check of 10 is never issued; otherwise the ninth digit must match (else CHECKSUM).
    return if (check != 10 && check == d[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksOrganisationDayCenturyAndTen() {
    expect("5201740019", null)
    expect("2902000080", null)
    expect("1201740709", ErrorKind.CHECKSUM)
    expect("1201743391", ErrorKind.STRUCTURE)
    expect("2902000088", ErrorKind.DATE)
}

// ==== deutschland-krankenversichertennummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Always ten characters (else LENGTH).
    if (s.length != 10) {
        return ErrorKind.LENGTH
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is STRUCTURE.
    if (!isUpper(s.substring(0, 1)) || !isDigits(s.substring(1))) {
        return ErrorKind.STRUCTURE
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    val position = s[0] - 'A' + 1
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    val digits = IntArray(10)
    digits[0] = position / 10
    digits[1] = position % 10
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    digitsOf(s.substring(1, 9)).copyInto(digits, 2)
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum = 0
    for (i in digits.indices) {
        val product = digits[i] * (if (i % 2 == 0) 1 else 2)
        sum += product / 10 + product % 10
    }
    // The last digit of the sum is the check digit in position 10 (else CHECKSUM).
    return if (sum % 10 == s[9] - '0') null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0123456780", ErrorKind.STRUCTURE)
}

// ==== polska-numer-identyfikacji-podatkowej
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    val d = digitsOf(s)
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    val remainder = weightedSum(d, intArrayOf(6, 5, 7, 2, 3, 4, 5, 6, 7)) % 11
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is CHECKSUM.
    return if (remainder != 10 && remainder == d[9]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("0234563218", ErrorKind.CHECKSUM)
}

// ==== united-kingdom-national-insurance-number
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else LENGTH).
    if (s.length != 9) {
        return ErrorKind.LENGTH
    }
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    val shape = firstOk(s[0]) &&
        firstOk(s[1]) &&
        s[1] != 'O' &&
        isDigits(s.substring(2, 8)) &&
        s[8] in 'A'..'D'
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is STRUCTURE.
    if (!shape || s.substring(0, 2) in listOf("BG", "GB", "KN", "NK", "NT", "TN", "ZZ")) {
        return ErrorKind.STRUCTURE
    }
    // There is no check digit, so the shape is all that can be verified.
    return null
}
/**
 * A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are never
 * used because they are easily misread.
 */
private fun firstOk(c: Char): Boolean = c in 'A'..'Z' && "DFIQUV".indexOf(c) < 0
// TESTS
@Test
fun coversProseExample() {
    expect("AB123456A", null)
}

// ==== danmark-personnummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly ten (else LENGTH).
    checkDigits(s, 10)?.let { return it }
    // Positions 5-6 are the year within the century.
    val yy = field(s.substring(4, 6))
    // Position 7, the first of the four serial digits, encodes the century.
    val d7 = field(s.substring(6, 7))
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    val century = if (d7 <= 3) {
        1900
    } else if (d7 == 4 || d7 == 9) {
        if (yy <= 36) 2000 else 1900
    } else {
        if (yy <= 57) 2000 else 1800
    }
    // Positions 3-4 month and 1-2 day; the full date must exist (else DATE). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    return if (isCalendarDate(century + yy, field(s.substring(2, 4)), field(s.substring(0, 2)))) {
        null
    } else {
        ErrorKind.DATE
    }
}
// TESTS
@Test
fun checksSeventhDigitCenturyMatrix() {
    expect("290200-4000", null)
    expect("290200-0000", ErrorKind.DATE)
    expect("290258-5000", ErrorKind.DATE)
    expect("290240-9000", null)
}

// ==== espana-codigo-de-identificacion-fiscal
private fun validateCompact(s: String): ErrorKind? {
    // Only digits and upper-case letters may appear (else CHARACTERS).
    if (!isUpperAlnum(s)) {
        return ErrorKind.CHARACTERS
    }
    // Eight digits plus one letter: nine characters (else LENGTH).
    if (s.length != 9) {
        return ErrorKind.LENGTH
    }
    // Positions 1-8 must be digits and position 9 a letter (else STRUCTURE).
    if (!isDigits(s.substring(0, 8)) || !isUpper(s.substring(8, 9))) {
        return ErrorKind.STRUCTURE
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    val table = "TRWAGMYFPDXBNJZSQVHLCKE"
    // The eight-digit number modulo 23 picks the letter (always below 23).
    val index = (number(s.substring(0, 8)) % 23).toInt()
    // Position 9 must be that letter; otherwise CHECKSUM.
    return if (table[index] == s[8]) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun coversWorkedCases() {
    expect("99111222J", null)
    expect("99111222M", ErrorKind.CHECKSUM)
}

// ==== nederland-burgerservice-nummer
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly nine (else LENGTH).
    checkDigits(s, 9)?.let { return it }
    // Digit values (Kotlin Ints are signed, as the last digit has a negative weight).
    val d = digitsOf(s)
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    val sum = weightedSum(d, intArrayOf(9, 8, 7, 6, 5, 4, 3, 2, -1))
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is CHECKSUM.
    return if (sum % 11 == 0 && sum != 0) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksElfproefAndRejectsAllZeros() {
    expect("111222333", null)
    expect("000000000", ErrorKind.CHECKSUM)
    expect("111222334", ErrorKind.CHECKSUM)
}

// ==== luxembourg-matricule
private fun validateCompact(s: String): ErrorKind? {
    // Only digits (else CHARACTERS), exactly thirteen (else LENGTH).
    checkDigits(s, 13)?.let { return it }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else DATE).
    if (!isCalendarDate(field(s.substring(0, 4)), field(s.substring(4, 6)), field(s.substring(6, 8)))) {
        return ErrorKind.DATE
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    val luhn = luhnValid(s.substring(0, 12))
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    val verhoeff = verhoeffValid(s.substring(0, 11) + s.substring(12))
    // Both check digits must hold; either failing is CHECKSUM.
    return if (luhn && verhoeff) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun rejectsEachCheckDigit() {
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", ErrorKind.CHECKSUM)
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", ErrorKind.CHECKSUM)
    // Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", ErrorKind.DATE)
}

@Test
fun coversWorkedCases() {
    expect("189312010573", ErrorKind.LENGTH)
}
