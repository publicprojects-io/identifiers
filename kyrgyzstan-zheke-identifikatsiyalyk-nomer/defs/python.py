# ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
def _validate_compact(s: str) -> ErrorKind | None:
    # A personal identification number (PIN) is fourteen digits.
    shape = _check_digits(s, 14)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    # Structure.
    if s[0] not in ("1", "2"):
        return ErrorKind.STRUCTURE
    # Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    # digit is not checked because its algorithm is not published.
    if _is_calendar_date(_field(s[5:9]), _field(s[3:5]), _field(s[1:3])):
        return None
    return ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("2150119901001", ErrorKind.LENGTH)
    expect("01501199010012", ErrorKind.STRUCTURE)
    expect("23002199010012", ErrorKind.DATE)
    expect("12902200050011", None)
