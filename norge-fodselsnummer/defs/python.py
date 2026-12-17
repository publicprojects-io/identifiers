# ==== norge-fodselsnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0:6] date, d[6:9] individual number, d[9] and d[10] check digits.
    d = _digits_of(s)
    # Positions 1-2 are the day and 3-4 the month of birth.
    day = _field(s[0:2])
    month = _field(s[2:4])
    # A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    # to the day; remove it to get the real day.
    if day > 40:
        day -= 40
    # An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if month > 40:
        month -= 40
    # Positions 5-6 are the year within the century.
    yy = _field(s[4:6])
    # Positions 7-9 are the individual number; its range, together with the year, fixes the
    # century of birth.
    serial = _field(s[6:9])
    # Allocation rules:
    #   000-499 -> 1900-1999
    #   500-749 with year 54-99 -> 1854-1899
    #   900-999 with year 40-99 -> 1940-1999
    #   500-999 with year 00-39 -> 2000-2039
    # Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    # birth year cannot be determined and the number is reported as Date.
    if serial < 500:
        century = 1900
    elif serial < 750 and yy >= 54:
        century = 1800
    elif serial >= 900 and yy >= 40:
        century = 1900
    elif yy < 40:
        century = 2000
    else:
        return ErrorKind.DATE
    # The resulting full date must exist, leap years included (else Date).
    if not _is_calendar_date(century + yy, month, day):
        return ErrorKind.DATE

    # Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    # written as 0. A result of 10 is kept as 10 so it can be rejected below.
    def k(weights: list[int]) -> int:
        n = 11 - _weighted_sum(d, weights) % 11
        return 0 if n == 11 else n

    # The first check digit (position 10) covers the nine date and individual digits.
    k1 = k([3, 7, 6, 1, 8, 9, 4, 5, 2])
    # The second check digit (position 11) covers those nine plus the first check digit.
    k2 = k([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])
    # Both must match their positions, and neither may be 10, because individual numbers
    # that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if k1 == d[9] and k2 == d[10] and k1 != 10 and k2 != 10:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("81010750160", ErrorKind.DATE)
    expect("11010750160", ErrorKind.CHECKSUM)
