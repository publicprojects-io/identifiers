# ==== sakartvelo-piradi-nomeri
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eleven digits. The check digit (position 2) is not checked because its
    # formula is not published.
    return _check_digits(s, 11)
# TESTS
def test_covers_worked_cases() -> None:
    expect("0100101234", ErrorKind.LENGTH)
