# ==== prathet-thai-lek-prajam-tua-prachachon
def _validate_compact(s: str) -> ErrorKind | None:
    # A Thai national ID number is thirteen digits (the first gives the person's category).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # The first twelve digits are weighted 13 down to 2 from the left.
    total = _weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    # The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    # It must equal the thirteenth digit, else Checksum.
    return None if (11 - total % 11) % 10 == d[12] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0101700203514", ErrorKind.CHECKSUM)
