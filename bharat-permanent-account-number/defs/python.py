# ==== bharat-permanent-account-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # A PAN is exactly ten characters.
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if not (_is_upper(s[:5]) and _is_digits(s[5:9]) and _is_upper(s[9:])):
        return ErrorKind.STRUCTURE
    # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    # Either failure is Structure. The check letter is not checked.
    return None if s[3] in "ABCFGHJLPT" and _field(s[5:9]) != 0 else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("ABCPE1234", ErrorKind.LENGTH)
    expect("ABCPE12345", ErrorKind.STRUCTURE)
    expect("ABCXE1234F", ErrorKind.STRUCTURE)
    expect("ABCPE0000F", ErrorKind.STRUCTURE)
    expect("ABCCE1234F", None)
