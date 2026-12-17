# ==== eire-individual-health-identifier
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: ten digits. No check digit is applied because the HSE publishes none.
    return _check_digits(s, 10)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456789", ErrorKind.LENGTH)
