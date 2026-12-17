# ==== luxembourg-matricule
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    # date must exist (else Date).
    if not _is_calendar_date(_field(s[0:4]), _field(s[4:6]), _field(s[6:8])):
        return ErrorKind.DATE
    # Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    # together must pass the Luhn test.
    luhn = _luhn_valid(s[:12])
    # Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    # digit), so it is tested on those eleven followed by the last digit.
    verhoeff = _verhoeff_valid(s[:11] + s[12:])
    # Both check digits must hold; either failing is Checksum.
    return None if luhn and verhoeff else ErrorKind.CHECKSUM
# TESTS
def test_rejects_each_check_digit() -> None:
    # The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", ErrorKind.CHECKSUM)
    # The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", ErrorKind.CHECKSUM)
    # Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", ErrorKind.DATE)


def test_covers_worked_cases() -> None:
    expect("189312010573", ErrorKind.LENGTH)
