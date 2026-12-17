# ==== slovensko-rodne-cislo
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    shape = _check_digits(s, 9, 10)
    if shape is not None:
        return shape
    # Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    yy = _field(s[0:2])
    month = _field(s[2:4])
    day = _field(s[4:6])
    # The nine-digit form was only issued before 1954; a nine-digit number with a year of
    # 54 or above is not a shape that exists (Structure).
    if len(s) == 9 and yy >= 54:
        return ErrorKind.STRUCTURE
    # Women have 50 added to the month; remove it.
    if month > 50:
        month -= 50
    # Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    # remove that too (a woman's month can thus be 71-82).
    if month > 20:
        month -= 20
    # Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    # the 2000s; everything else is from the 1900s.
    year = 2000 + yy if len(s) == 10 and yy < 54 else 1900 + yy
    # The full date must exist in that year (else Date).
    if not _is_calendar_date(year, month, day):
        return ErrorKind.DATE
    # The old nine-digit numbers have no check digit, so a valid date is all there is.
    if len(s) == 9:
        return None
    # Positions 1-9 and the check digit in position 10.
    first9 = _number(s[:9])
    check = _number(s[9:])
    # The check digit makes the whole ten-digit number divisible by 11. When the first nine
    # modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    # a check of 0 instead. Neither case holding is a Checksum error.
    if _number(s) % 11 == 0 or (first9 % 11 == 10 and check == 0):
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_nine_digit_overflow_month_and_mod11() -> None:
    expect("530101/123", None)
    expect("540101/123", ErrorKind.STRUCTURE)
    expect("047101/0012", None)
    expect("800101/0040", None)
    expect("010229/0016", ErrorKind.DATE)
    expect("736028/5164", ErrorKind.CHECKSUM)
