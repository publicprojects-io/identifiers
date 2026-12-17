# ==== australia-individual-healthcare-identifier
def _validate_compact(s: str) -> ErrorKind | None:
    # An IHI is sixteen digits, in the same format as a card number.
    shape = _check_digits(s, 16)
    if shape is not None:
        return shape
    # 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    # individual (providers and organisations use 1 and 2); any other start is Structure.
    if not s.startswith("800360"):
        return ErrorKind.STRUCTURE
    # The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("800360876543210", ErrorKind.LENGTH)
    expect("0003608765432109", ErrorKind.STRUCTURE)
    expect("8003600765432109", ErrorKind.CHECKSUM)
