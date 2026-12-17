# ==== nederland-paspoort-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Dutch passports and identity cards share one document-number layout.
    return _dutch_document_number(s)


def _dutch_document_number(s: str) -> ErrorKind | None:
    """Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
    ``CHARACTERS`` or ``LENGTH``), two letters first, a digit last, and no letter O anywhere
    (else ``STRUCTURE``). No check digit is published, so none is applied."""
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The document number is always nine characters.
    if len(s) != 9:
        return ErrorKind.LENGTH
    # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    # letter O is never issued so it cannot be confused with the digit 0.
    shape = _is_upper(s[:2]) and "0" <= s[8] <= "9" and "O" not in s
    # Any deviation from that layout is a Structure error.
    return None if shape else ErrorKind.STRUCTURE
# TESTS
def test_rejects_the_letter_o() -> None:
    # The letter O is never used in a document number.
    expect("SPOCI2014", ErrorKind.STRUCTURE)
    # The second character must be a letter, not a digit.
    expect("S1ECI2014", ErrorKind.STRUCTURE)
    # The last character must be a digit.
    expect("SPECI201X", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("SPECI201", ErrorKind.LENGTH)
