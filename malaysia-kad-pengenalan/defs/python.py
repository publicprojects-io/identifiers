# ==== malaysia-kad-pengenalan
def _validate_compact(s: str) -> ErrorKind | None:
    # A MyKad number is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    # February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    # digit odd for men) are not checked. An impossible date is Date.
    return None if _is_month_day(_field(s[2:4]), _field(s[4:6])) else ErrorKind.DATE
# TESTS
def test_checks_month_day_and_leap_day() -> None:
    expect("800101-14-5678", None)
    expect("990229-14-5678", None)
    expect("800230-14-5678", ErrorKind.DATE)
