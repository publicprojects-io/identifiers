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
