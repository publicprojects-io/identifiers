# ==== nederland-burgerservice-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly nine (else Length).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digit values; Python integers are signed, and the last digit has a negative weight.
    d = _digits_of(s)
    # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    total = _weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1])
    # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    # issued. Either failure is Checksum.
    return None if total % 11 == 0 and total != 0 else ErrorKind.CHECKSUM
# TESTS
def test_checks_elfproef_and_rejects_all_zeros() -> None:
    expect("111222333", None)
    expect("000000000", ErrorKind.CHECKSUM)
    expect("111222334", ErrorKind.CHECKSUM)
