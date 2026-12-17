// ==== slovensko-rodne-cislo
static E validate_compact(const char *s, size_t n) {
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    E r = check_digits(s, n, (const size_t[]){9, 10}, 2);
    if (r != E_OK) {
        return r;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    uint32_t yy = field(s, 2);
    uint32_t month = field(s + 2, 2);
    uint32_t day = field(s + 4, 2);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (n == 9 && yy >= 54) {
        return E_STRUCTURE;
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
    uint32_t year = n == 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!is_calendar_date(year, month, day)) {
        return E_DATE;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (n == 9) {
        return E_OK;
    }
    // Positions 1-9 and the check digit in position 10.
    uint64_t first9 = number(s, 9);
    uint64_t check = number(s + 9, n - 9);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (number(s, n) % 11 == 0 || (first9 % 11 == 10 && check == 0)) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_nine_digit_overflow_month_and_mod11(void) {
    expect("530101/123", E_OK);
    expect("540101/123", E_STRUCTURE);
    expect("047101/0012", E_OK);
    expect("800101/0040", E_OK);
    expect("010229/0016", E_DATE);
    expect("736028/5164", E_CHECKSUM);
}
