# ==== colombia-cedula-de-ciudadania
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return _check_digits(s, 6, 7, 8, 9, 10)
# TESTS
def test_covers_worked_cases() -> None:
    expect("10203040500", ErrorKind.LENGTH)
