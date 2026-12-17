# ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
def _validate_compact(s: str) -> ErrorKind | None:
    # A VOEN is ten digits.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    # The ninth digit is not checked because its algorithm is not published.
    return None if s[9] in ("1", "2") else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("140005742", ErrorKind.LENGTH)
    expect("1400057423", ErrorKind.STRUCTURE)
    expect("1525855852", None)
