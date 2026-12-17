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
