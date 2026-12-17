# ==== united-kingdom-national-health-service-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits are allowed (else Characters), and exactly ten of them (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    d = _digits_of(s)
    # Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    # and keep the remainder modulo 11; the tenth digit is not weighted.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    check = 0 if remainder == 0 else 11 - remainder
    # A check of 10 cannot be written as one digit, so such numbers are never issued; any
    # other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 or check != d[9]:
        return ErrorKind.CHECKSUM
    # All rules passed.
    return None
# TESTS
def test_checks_modulus11_and_unissued_ten() -> None:
    expect("9434765080", None)
    expect("9434765030", ErrorKind.CHECKSUM)
    expect("9434765918", ErrorKind.CHECKSUM)
