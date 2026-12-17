# ==== turkiye-tc-kimlik-numarasi
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Numbers are never issued with a leading zero (Structure).
    if s.startswith("0"):
        return ErrorKind.STRUCTURE
    # Digit values (Python integers are signed, so the first check may go negative).
    d = _digits_of(s)
    # Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    odd = d[0] + d[2] + d[4] + d[6] + d[8]
    # Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    even = d[1] + d[3] + d[5] + d[7]
    # First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    # Python's % keeps the result in 0..10 even when the difference is negative.
    if (odd * 7 - even) % 10 != d[9]:
        return ErrorKind.CHECKSUM
    # Second check digit (position 11): the last digit of the sum of the first ten digits.
    return None if sum(d[:10]) % 10 == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("00000000146", ErrorKind.STRUCTURE)
    expect("20000000146", ErrorKind.CHECKSUM)
