# ==== pilipinas-philsys-card-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: sixteen digits. No check digit is applied because none is published.
    return _check_digits(s, 16)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456789012", ErrorKind.LENGTH)
