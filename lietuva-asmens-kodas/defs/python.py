# ==== lietuva-asmens-kodas
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0] century and sex, d[1:7] YYMMDD, d[7:10] serial, d[10] check.
    d = _digits_of(s)
    # The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if not 1 <= d[0] <= 6:
        return ErrorKind.STRUCTURE
    # 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) // 2 is 0, 1 or 2.
    century = 1800 + (d[0] - 1) // 2 * 100
    # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[1:3]), _field(s[3:5]), _field(s[5:7])):
        return ErrorKind.DATE
    # First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    check = _weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11
    # A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if check == 10:
        check = _weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11
        # If that is 10 as well, the check digit is 0.
        if check == 10:
            check = 0
    # The eleventh digit must match; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("03309240064", ErrorKind.STRUCTURE)
    expect("33319240064", ErrorKind.DATE)
    expect("13309240064", ErrorKind.CHECKSUM)
