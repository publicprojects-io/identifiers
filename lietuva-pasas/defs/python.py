# ==== lietuva-pasas
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eight digits. No check digit is applied because none is published.
    return _check_digits(s, 8)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567", ErrorKind.LENGTH)
