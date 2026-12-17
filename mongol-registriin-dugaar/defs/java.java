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
