# ==== united-states-social-security-number
def _validate_compact(s: str) -> ErrorKind | None:
    # An SSN is nine digits.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digits 1-3 are the area number.
    area = _field(s[:3])
    # The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    # (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    # Structure; there is no checksum, so nothing else can be verified.
    if area == 0 or area == 666 or area >= 900 or s[3:5] == "00" or s[5:] == "0000":
        return ErrorKind.STRUCTURE
    return None
# TESTS
def test_checks_excluded_area_group_and_serial() -> None:
    expect("123-45-6789", None)
    expect("000-45-6789", ErrorKind.STRUCTURE)
    expect("666-45-6789", ErrorKind.STRUCTURE)
    expect("900-45-6789", ErrorKind.STRUCTURE)
    expect("123-00-6789", ErrorKind.STRUCTURE)
    expect("123-45-0000", ErrorKind.STRUCTURE)
