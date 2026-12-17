# ==== latvija-personas-kods
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # New-style codes start with 32 and are otherwise random: no date and no check digit,
    # so nothing more can be verified.
    if s.startswith("32"):
        return None
    # Digit values: d[0:6] DDMMYY, d[6] century, d[7:10] serial, d[10] check digit.
    d = _digits_of(s)
    # Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2:
        return ErrorKind.STRUCTURE
    # 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    century = 1800 + d[6] * 100
    # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[4:6]), _field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    # weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
    total = _weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
    # The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    # The sum is at most 9 * 55 = 495, so 1101 - sum is positive.
    check = (1101 - total) % 11 % 10
    # The eleventh digit must match; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_checks_modern_prefix_and_legacy_century() -> None:
    expect("32009999999", None)
    expect("290200-20017", None)
    expect("290200-00017", ErrorKind.DATE)
    expect("161175-39997", ErrorKind.STRUCTURE)
    expect("161175-19998", ErrorKind.CHECKSUM)
