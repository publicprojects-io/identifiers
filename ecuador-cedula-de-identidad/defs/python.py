# ==== ecuador-cedula-de-identidad
def _validate_compact(s: str) -> ErrorKind | None:
    # A cédula is exactly ten digits.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    # Ecuadorians registered abroad.
    province = _field(s[0:2])
    # Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    # the RUC numbering). A bad province or third digit is reported as Structure.
    if not (1 <= province <= 24 or province == 30) or d[2] > 5:
        return ErrorKind.STRUCTURE
    # Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    # A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    total = 0
    for i, n in enumerate(d[:9]):
        # Even positions (first, third, ...) are doubled; odd positions are kept.
        product = n * (2 if i % 2 == 0 else 1)
        # Reduce a product of 10 to 18 to its digit sum.
        total += product - 9 if product > 9 else product
    # The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return None if (10 - total % 10) % 10 == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_checks_province_abroad_and_person_digit() -> None:
    expect("1710034065", None)
    expect("3010034068", None)
    expect("2510034065", ErrorKind.STRUCTURE)
    expect("1760034065", ErrorKind.STRUCTURE)
    expect("1710034066", ErrorKind.CHECKSUM)
