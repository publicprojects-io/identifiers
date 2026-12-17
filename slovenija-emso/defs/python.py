# ==== slovenija-emso
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Digit values: d[0:7] DDMMYYY, d[7:9] region, d[9:12] serial, d[12] check digit.
    d = _digits_of(s)
    # Positions 5-7 are the last three digits of the year of birth.
    yyy = _field(s[4:7])
    # Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    # is 1976).
    year = 2000 + yyy if yyy < 100 else 1000 + yyy
    # Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if not _is_calendar_date(year, _field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    # minus the remainder modulo 11, with 11 written as 0.
    check = 11 - _weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    if check == 11:
        check = 0
    # A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    # thirteenth digit must match. Both failures are Checksum.
    return None if check != 10 and check == d[12] else ErrorKind.CHECKSUM
# TESTS
def test_checks_millennium_year_and_unissued_ten() -> None:
    expect("2902000500004", None)
    expect("0101006500030", None)
    expect("0101006500090", ErrorKind.CHECKSUM)
    expect("2902900500004", ErrorKind.DATE)
