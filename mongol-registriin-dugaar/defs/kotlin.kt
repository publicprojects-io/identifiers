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
