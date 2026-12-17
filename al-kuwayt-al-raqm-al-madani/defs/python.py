# ==== al-kuwayt-al-raqm-al-madani
def _validate_compact(s: str) -> ErrorKind | None:
    # A Civil ID number is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    # is a Structure error.
    if not 2 <= d[0] <= 3:
        return ErrorKind.STRUCTURE
    # Map 2 to 1900 and 3 to 2000.
    century = 1700 + d[0] * 100
    # Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if not _is_calendar_date(century + _field(s[1:3]), _field(s[3:5]), _field(s[5:7])):
        return ErrorKind.DATE
    # The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    check = 11 - _weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11
    # A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    # digit must equal it. Either failure is Checksum.
    return None if check < 10 and check == d[11] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("29001150123", ErrorKind.LENGTH)
    expect("190011501239", ErrorKind.STRUCTURE)
    expect("290013501239", ErrorKind.DATE)
    expect("290011501238", ErrorKind.CHECKSUM)
    expect("290011501247", None)
    expect("000000000027", ErrorKind.STRUCTURE)
