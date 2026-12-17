# ==== espana-codigo-de-identificacion-fiscal
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Eight digits plus one letter: nine characters (else Length).
    if len(s) != 9:
        return ErrorKind.LENGTH
    # Positions 1-8 must be digits and position 9 a letter (else Structure).
    if not _is_digits(s[:8]) or not "A" <= s[8] <= "Z":
        return ErrorKind.STRUCTURE
    # The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    # I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    table = "TRWAGMYFPDXBNJZSQVHLCKE"
    # The eight-digit number modulo 23 picks the letter (always below 23).
    # Position 9 must be that letter; otherwise Checksum.
    return None if table[_number(s[:8]) % 23] == s[8] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("99111222J", None)
    expect("99111222M", ErrorKind.CHECKSUM)
