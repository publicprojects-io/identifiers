# ==== france-numero-d-identification-au-repertoire
def _validate_compact(s: str) -> ErrorKind | None:
    # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    # including lower case, or an empty string, is a Characters error.
    if s == "" or not all("0" <= c <= "9" or c in ("A", "B") for c in s):
        return ErrorKind.CHARACTERS
    # Thirteen-character body plus a two-digit key.
    if len(s) != 15:
        return ErrorKind.LENGTH
    # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    # may hold a letter.
    department = s[5:7]
    # Everything before and after the department must be digits, and the department itself
    # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        not _is_digits(s[:5])
        or not (_is_digits(department) or department in ("2A", "2B"))
        or not _is_digits(s[7:])
    ):
        return ErrorKind.STRUCTURE
    # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    # whole island was department 20), turning the body into a plain 13-digit number.
    body = s[:13].replace("2A", "19").replace("2B", "18")
    # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if 97 - _modulo(body, 97) == _number(s[13:]):
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("A55081416802538", ErrorKind.STRUCTURE)
    expect("055081416802538", ErrorKind.CHECKSUM)
