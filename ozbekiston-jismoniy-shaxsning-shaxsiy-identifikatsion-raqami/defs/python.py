# ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters), fourteen of them (else Length).
    shape = _check_digits(s, 14)
    if shape is not None:
        return shape
    # Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    # other values are a Structure error. No check digit is applied because none is published.
    return None if "1" <= s[0] <= "6" else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("3123456789012", ErrorKind.LENGTH)
    expect("01234567890123", ErrorKind.STRUCTURE)
