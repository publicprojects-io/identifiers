# ==== pakistan-computerized-national-identity-card
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters), thirteen of them (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    # they are a Structure error. There is no check digit to apply.
    return None if "1" <= s[0] <= "7" else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("352021234567", ErrorKind.LENGTH)
    expect("0520212345671", ErrorKind.STRUCTURE)
