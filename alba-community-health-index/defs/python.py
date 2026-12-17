# ==== alba-community-health-index
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten of them (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    # century, so only a month/day pair that exists in some year (29 February included) is
    # required; anything else is reported as Date.
    if not _is_month_day(_field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Digit values: d[0:6] date, d[6:8] serial, d[8] sex (odd male, even female), d[9] check.
    d = _digits_of(s)
    # Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # 11 minus the remainder, with 11 written as 0.
    check = 0 if remainder == 0 else 11 - remainder
    # A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if check == 10 or check != d[9]:
        return ErrorKind.CHECKSUM
    # Date and check digit are both valid.
    return None
# TESTS
def test_rejects_wrong_check_and_bad_date() -> None:
    # The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", ErrorKind.CHECKSUM)
    # Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", ErrorKind.DATE)
    # Nine digits is one short of the required ten.
    expect("010101001", ErrorKind.LENGTH)
