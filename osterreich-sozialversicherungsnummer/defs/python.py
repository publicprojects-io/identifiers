# ==== osterreich-sozialversicherungsnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:3] serial, d[3] check digit, d[4:10] DDMMYY.
    d = _digits_of(s)
    # Serial numbers never start with 0 (Structure).
    if d[0] == 0:
        return ErrorKind.STRUCTURE
    # Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    # pair only needs to exist in some year, 29 February included (else Date).
    if not _is_month_day(_field(s[6:8]), _field(s[4:6])):
        return ErrorKind.DATE
    # Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    # 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    remainder = _weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11
    # A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    # otherwise the fourth digit must match. Both failures are Checksum.
    return None if remainder != 10 and remainder == d[3] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0237010180", ErrorKind.STRUCTURE)
