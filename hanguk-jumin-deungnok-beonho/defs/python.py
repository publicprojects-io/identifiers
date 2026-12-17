# ==== hanguk-jumin-deungnok-beonho
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters), thirteen of them (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    # 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    if s[6] in "90":
        century = 1800
    elif s[6] in "1256":
        century = 1900
    else:
        century = 2000
    # Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    # must exist, else a Date error. The legacy check digit is not applied because numbers
    # issued since October 2020 no longer satisfy it.
    if _is_calendar_date(century + _field(s[0:2]), _field(s[2:4]), _field(s[4:6])):
        return None
    return ErrorKind.DATE
# TESTS
def test_uses_the_century_digit() -> None:
    # Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", None)
    # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", ErrorKind.DATE)


def test_covers_worked_cases() -> None:
    expect("800101123456", ErrorKind.LENGTH)
