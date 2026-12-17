# ==== yisrael-teudat-zehut
def _validate_compact(s: str) -> ErrorKind | None:
    # The full nine-digit form, including leading zeros, is required.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    total = 0
    for i, n in enumerate(_digits_of(s)):
        # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        product = n * (1 if i % 2 == 0 else 2)
        # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product - 9 if product > 9 else product
    # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return None if total % 10 == 0 else ErrorKind.CHECKSUM
# TESTS
def test_checks_nine_digits_and_luhn() -> None:
    expect("000000018", None)
    expect("18", ErrorKind.LENGTH)
    expect("000000019", ErrorKind.CHECKSUM)
