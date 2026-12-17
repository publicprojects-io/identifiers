# ==== polska-numer-identyfikacji-podatkowej
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:3] tax office code, d[3:9] serial, d[9] check digit.
    d = _digits_of(s)
    # The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    remainder = _weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11
    # The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    # issued. A mismatch or a 10 is Checksum.
    return None if remainder != 10 and remainder == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0234563218", ErrorKind.CHECKSUM)
