# ==== sverige-personnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), ten or twelve of them (else Length).
    shape = _check_digits(s, 10, 12)
    if shape is not None:
        return shape
    # The twelve-digit form only adds the two century digits in front, so dropping them gives
    # the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    ten = s[2:] if len(s) == 12 else s
    # In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    mm = _field(ten[2:4])
    dd = _field(ten[4:6])
    # A samordningsnummer (coordination number, for people not registered as residents)
    # adds 60 to the day of birth; subtract it to recover the real day.
    if dd > 60:
        dd -= 60
    # With a four-digit year the full calendar date can be checked, leap years included.
    # With only YY the century is unknown, so just the month and day ranges are checked.
    if len(s) == 12:
        date_ok = _is_calendar_date(_field(s[0:4]), mm, dd)
    else:
        date_ok = 1 <= mm <= 12 and 1 <= dd <= 31
    # An impossible date is reported as Date.
    if not date_ok:
        return ErrorKind.DATE
    # The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    # ten digits; the century digits of the long form are not part of it.
    return None if _luhn_valid(ten) else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Remove the usual separators, and also "+", which in the printed form replaces "-" for
    # people aged 100 or more and so carries no information the digits need.
    return _strip_separators(value).replace("+", "")
# TESTS
def test_checks_plus_coordination_and_leap_years() -> None:
    expect("811218+9876", None)
    expect("811278-9873", None)
    expect("20000229-2399", None)
    expect("19000229-2399", ErrorKind.DATE)
    expect("19811218-9877", ErrorKind.CHECKSUM)
