# ==== portugal-numero-de-identificacao-fiscal
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly nine (else Length).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digit values: d[0:8] the number, d[8] the check digit.
    d = _digits_of(s)
    # Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    # remainder modulo 11, so 1 to 11.
    check = 11 - _weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    # must match; otherwise Checksum.
    return None if (0 if check >= 10 else check) == d[8] else ErrorKind.CHECKSUM
# TESTS
def test_checks_ten_and_eleven_map_to_zero() -> None:
    expect("123456789", None)
    expect("200000080", None)
    expect("200000020", None)
    expect("123456780", ErrorKind.CHECKSUM)
