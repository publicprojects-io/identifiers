# ==== bharat-ayushman-bharat-health-account-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: fourteen digits. No check digit is applied because none is published.
    return _check_digits(s, 14)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567890123", ErrorKind.LENGTH)
