# ==== schweiz-ahv-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    # Switzerland; any other prefix is not an AHV number (Structure).
    if not s.startswith("756"):
        return ErrorKind.STRUCTURE
    # Digit values: d[0:3] country prefix, d[3:12] the person's number, d[12] check digit.
    d = _digits_of(s)
    # EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    # ... (even index weight 1, odd index weight 3) and added up.
    total = sum(n * (1 if i % 2 == 0 else 3) for i, n in enumerate(d[:12]))
    # The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    # a mismatch with the thirteenth digit is Checksum.
    return None if (10 - total % 10) % 10 == d[12] else ErrorKind.CHECKSUM
# TESTS
def test_checks_country_prefix_and_ean13() -> None:
    expect("756.9217.0706.00", None)
    expect("755.9217.0769.85", ErrorKind.STRUCTURE)
    expect("756.9217.0769.84", ErrorKind.CHECKSUM)
