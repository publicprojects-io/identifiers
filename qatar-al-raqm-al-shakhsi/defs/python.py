# ==== qatar-al-raqm-al-shakhsi
def _validate_compact(s: str) -> ErrorKind | None:
    # A QID is eleven digits.
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # The first digit is the century of birth: 2 or 3; anything else is Structure.
    return None if s[0] in ("2", "3") else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("2856341234", ErrorKind.LENGTH)
    expect("18563412345", ErrorKind.STRUCTURE)
