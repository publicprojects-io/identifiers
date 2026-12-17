# ==== guatemala-codigo-unico-de-identificacion
def _validate_compact(s: str) -> ErrorKind | None:
    # Number of municipalities in each of the 22 departments, indexed by department code
    # minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    municipalities = (
        17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17
    )
    # Digits only (else Characters), thirteen of them (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    # (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    department = _field(s[9:11])
    municipality = _field(s[11:13])
    # Look up the municipality count for the department; department 00 and codes above 22
    # fall off the table, both reported as Structure.
    if not 1 <= department <= len(municipalities):
        return ErrorKind.STRUCTURE
    count = municipalities[department - 1]
    # The municipality must be 01 up to that department's count, else Structure.
    return None if 1 <= municipality <= count else ErrorKind.STRUCTURE
# TESTS
def test_checks_department_and_municipality() -> None:
    # Department 23 does not exist.
    expect("2643138602301", ErrorKind.STRUCTURE)
    # Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", ErrorKind.STRUCTURE)
    # Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", None)


def test_covers_worked_cases() -> None:
    expect("264313860010", ErrorKind.LENGTH)
