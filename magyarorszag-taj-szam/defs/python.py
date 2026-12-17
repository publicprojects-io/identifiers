# ==== magyarorszag-taj-szam
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly nine (else Length).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digit values: d[0:8] the serial, d[8] the check digit.
    d = _digits_of(s)
    # Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    # must equal the ninth digit, otherwise Checksum.
    if _weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8]:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_alternating_three_seven_weights() -> None:
    expect("111 111 110", None)
    expect("123 456 788", None)
    expect("111 111 111", ErrorKind.CHECKSUM)
