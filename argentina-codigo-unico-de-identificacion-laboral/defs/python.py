# ==== argentina-codigo-unico-de-identificacion-laboral
def _validate_compact(s: str) -> ErrorKind | None:
    # A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    # yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if s[:2] not in ("20", "23", "24", "27", "30", "33", "34"):
        return ErrorKind.STRUCTURE
    d = _digits_of(s)
    # Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    # before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    n = 11 - _weighted_sum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    check = 0 if n == 11 else n
    # A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    # 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return None if check != 10 and check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("2012345678", ErrorKind.LENGTH)
    expect("00123456786", ErrorKind.STRUCTURE)
    expect("30123456786", ErrorKind.CHECKSUM)
