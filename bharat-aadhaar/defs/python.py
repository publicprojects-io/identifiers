# ==== bharat-aadhaar
def _validate_compact(s: str) -> ErrorKind | None:
    # An Aadhaar number is always twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    # issued, so it is reported as Structure.
    if s.startswith(("0", "1")):
        return ErrorKind.STRUCTURE
    # The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    # every swap of adjacent digits. A failure is reported as Checksum.
    return None if _verhoeff_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_rejects_a_leading_one_and_a_wrong_check() -> None:
    # A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", ErrorKind.STRUCTURE)
    # The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", ErrorKind.CHECKSUM)
