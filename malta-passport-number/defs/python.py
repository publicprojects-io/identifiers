# ==== malta-passport-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: seven digits. No check digit is applied because none is published.
    return _check_digits(s, 7)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456", ErrorKind.LENGTH)
