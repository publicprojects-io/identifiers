# ==== viet-nam-can-cuoc-cong-dan
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: twelve digits. No check digit is applied because none is published.
    return _check_digits(s, 12)
# TESTS
def test_covers_worked_cases() -> None:
    expect("00108012345", ErrorKind.LENGTH)
