# ==== iran-kod-e-melli
def _validate_compact(s: str) -> ErrorKind | None:
    # A national code is ten digits (the first three identify the issuing office).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    # common placeholder input, so ten identical digits are rejected as Structure.
    if all(c == s[0] for c in s):
        return ErrorKind.STRUCTURE
    d = _digits_of(s)
    # The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    check = remainder if remainder < 2 else 11 - remainder
    # The tenth digit must equal the computed check, else Checksum.
    return None if check == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_checks_repeated_digits_and_low_remainders() -> None:
    expect("0499370899", None)
    expect("0499370090", None)
    expect("0499370041", None)
    expect("1111111111", ErrorKind.STRUCTURE)
    expect("0499370890", ErrorKind.CHECKSUM)
