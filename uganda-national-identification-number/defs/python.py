# ==== uganda-national-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # A NIN is exactly fourteen characters.
    if len(s) != 14:
        return ErrorKind.LENGTH
    # Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    # is Structure.
    return None if _is_upper(s[:2]) and _is_digits(s[2:10]) else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("CM90123456ABC", ErrorKind.LENGTH)
    expect("C190123456ABCD", ErrorKind.STRUCTURE)
    expect("CM9012345AABCD", ErrorKind.STRUCTURE)
    expect("CF85012345678X", None)
