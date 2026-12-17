// ==== slovensko-rodne-cislo
private static ErrorKind validateCompact(String s) {
    // Only digits (else CHARACTERS); nine (old format) or ten (with check digit), else LENGTH.
    ErrorKind shape = checkDigits(s, 9, 10);
    if (shape != null) {
        return shape;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    int yy = field(s.substring(0, 2));
    int month = field(s.substring(2, 4));
    int day = field(s.substring(4, 6));
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (STRUCTURE).
    if (s.length() == 9 && yy >= 54) {
        return ErrorKind.STRUCTURE;
    }
    // Women have 50 added to the month; remove it.
    if (month > 50) {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20) {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    int year = s.length() == 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else DATE).
    if (!isCalendarDate(year, month, day)) {
        return ErrorKind.DATE;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.length() == 9) {
        return null;
    }
    // Positions 1-9 and the check digit in position 10.
    long first9 = number(s.substring(0, 9));
    long check = number(s.substring(9));
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a CHECKSUM error.
    if (number(s) % 11 == 0 || (first9 % 11 == 10 && check == 0)) {
        return null;
    }
    return ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksNineDigitOverflowMonthAndMod11() {
    expect("530101/123", null);
    expect("540101/123", ErrorKind.STRUCTURE);
    expect("047101/0012", null);
    expect("800101/0040", null);
    expect("010229/0016", ErrorKind.DATE);
    expect("736028/5164", ErrorKind.CHECKSUM);
}
