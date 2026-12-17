# ==== south-africa-identity-number
def _validate_compact(s: str) -> ErrorKind | None:
    # A South African ID number is thirteen digits.
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    # is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if not _is_month_day(_field(s[2:4]), _field(s[4:6])):
        return ErrorKind.DATE
    # Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    # Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if s[10] not in ("0", "1"):
        return ErrorKind.STRUCTURE
    # Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    # check over the whole number; failure is Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("8001015009287", ErrorKind.STRUCTURE)
