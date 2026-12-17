# ==== libya-al-raqm-al-watani
def _validate_compact(s: str) -> ErrorKind | None:
    # A national number is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if s[0] not in ("1", "2"):
        return ErrorKind.STRUCTURE
    # Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    # check digit is not checked because its algorithm is not published.
    return None if 1900 <= _field(s[1:5]) <= 2099 else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("11980001234", ErrorKind.LENGTH)
    expect("319800012345", ErrorKind.STRUCTURE)
    expect("118800012345", ErrorKind.STRUCTURE)
    expect("220050012345", None)
