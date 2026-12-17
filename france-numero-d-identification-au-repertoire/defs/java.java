// ==== france-numero-d-identification-au-repertoire
private static ErrorKind validateCompact(String s) {
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a CHARACTERS error.
    if (s.isEmpty()) {
        return ErrorKind.CHARACTERS;
    }
    for (int i = 0; i < s.length(); i++) {
        char c = s.charAt(i);
        if (!((c >= '0' && c <= '9') || c == 'A' || c == 'B')) {
            return ErrorKind.CHARACTERS;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (s.length() != 15) {
        return ErrorKind.LENGTH;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    String department = s.substring(5, 7);
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a STRUCTURE error.
    if (!isDigits(s.substring(0, 5))
        || !(isDigits(department) || department.equals("2A") || department.equals("2B"))
        || !isDigits(s.substring(7))) {
        return ErrorKind.STRUCTURE;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    String body = s.substring(0, 13).replace("2A", "19").replace("2B", "18");
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is CHECKSUM.
    return 97 - modulo(body, 97) == number(s.substring(13)) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void coversWorkedCases() {
    expect("A55081416802538", ErrorKind.STRUCTURE);
    expect("055081416802538", ErrorKind.CHECKSUM);
}
