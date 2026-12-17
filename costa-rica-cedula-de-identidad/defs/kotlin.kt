// ==== costa-rica-cedula-de-identidad
private fun validateCompact(s: String): ErrorKind? {
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    checkDigits(s, 9, 10)?.let { return it }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    var t = s
    if (t.length == 10) {
        if (!t.startsWith("0")) {
            return ErrorKind.STRUCTURE
        }
        t = t.substring(1)
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return if (t.startsWith("0")) ErrorKind.STRUCTURE else null
}
/**
 * True when [c] is white space as Rust's char::is_whitespace defines it (the Unicode
 * White_Space set). This differs from Char.isWhitespace: Rust also counts U+0085 and the
 * no-break spaces, and does not count U+001C to U+001F. Every such character is in the BMP.
 */
private fun isRustWhitespace(c: Char): Boolean =
    c in '\t'..'\r' || c == ' ' || c == '\u0085' || c == '\u00a0' || c == '\u1680' ||
        c in '\u2000'..'\u200a' || c == '\u2028' || c == '\u2029' || c == '\u202f' ||
        c == '\u205f' || c == '\u3000'
private fun compactUnchecked(value: String): String {
    // Trim white space as Rust's str::trim does (the Unicode White_Space set).
    var start = 0
    var end = value.length
    while (start < end && isRustWhitespace(value[start])) {
        start++
    }
    while (end > start && isRustWhitespace(value[end - 1])) {
        end--
    }
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout
    // (Kotlin's split keeps empty parts, as Rust's split does).
    val parts = value.substring(start, end).split('-')
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts.size == 3 && isDigits(parts[0]) && isDigits(parts[1]) && isDigits(parts[2]) &&
        parts[0].length == 1 && parts[1].length <= 4 && parts[2].length <= 4
    ) {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return parts[0] + parts[1].padStart(4, '0') + parts[2].padStart(4, '0')
    }
    // Any other written form: just remove separators and let validateCompact judge it.
    return stripSeparators(value)
}
// TESTS
@Test
fun readsTheDashedForm() {
    // The dashed form with short parts is zero-padded to nine digits.
    assertEquals("106130584", compact("1-613-584"))
    // That padded form is then accepted.
    expect("1-613-584", null)
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    assertEquals("106130584", compact("\u00a01-613-584\u3000"))
    expect("\u00a01-613-584\u3000", null)
    expect("\u001c1-613-584", ErrorKind.CHARACTERS)
    // The ten-digit form with a leading zero is accepted.
    expect("0106130584", null)
    // After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", ErrorKind.STRUCTURE)
}

@Test
fun coversWorkedCases() {
    expect("10613058", ErrorKind.LENGTH)
}
