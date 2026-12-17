# ==== senegal-carte-d-identite-biometrique-cedeao
def _validate_compact(s: str) -> ErrorKind | None:
    # A card number is seventeen digits.
    shape = _check_digits(s, 17)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if s[0] not in ("1", "2"):
        return ErrorKind.STRUCTURE
    # Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if _is_calendar_date(_field(s[3:7]), _field(s[7:9]), _field(s[9:11])):
        return None
    return ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("1011980011512345", ErrorKind.LENGTH)
    expect("30119800115123456", ErrorKind.STRUCTURE)
    expect("10119800230123456", ErrorKind.DATE)
    expect("21420000229000011", None)
