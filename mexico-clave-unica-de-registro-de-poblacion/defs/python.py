# ==== mexico-clave-unica-de-registro-de-poblacion
def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    # else (lower case, spaces, punctuation) is Characters.
    if s == "" or not all("0" <= c <= "9" or "A" <= c <= "Z" or c == "Ñ" for c in s):
        return ErrorKind.CHARACTERS
    # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters;
    # a Python str counts characters (code points), so len(s) is the Rust chars().count().
    if len(s) != 18:
        return ErrorKind.LENGTH
    # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if "Ñ" in s:
        return ErrorKind.STRUCTURE
    # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    # consonants of the names (five letters together), 17 a digit or letter that tells apart
    # people with the same data (and marks the century), 18 the check digit.
    shape = (
        _is_upper(s[0:4])
        and _is_digits(s[4:10])
        and s[10] in "HMX"
        and _is_upper(s[11:16])
        and _is_upper_alnum(s[16:17])
        and "0" <= s[17] <= "9"
    )
    # A character of the right kind in the wrong place is Structure.
    if not shape:
        return ErrorKind.STRUCTURE
    # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    # here, so 29 February is accepted for any year; an impossible day is Date.
    if not _is_month_day(_field(s[6:8]), _field(s[8:10])):
        return ErrorKind.DATE
    # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    def value(c: str) -> int:
        if "0" <= c <= "9":
            return ord(c) - 48
        if "A" <= c <= "N":
            return ord(c) - 65 + 10
        return ord(c) - 65 + 11

    # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    total = sum(value(c) * (18 - i) for i, c in enumerate(s[:17]))
    # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return None if (10 - total % 10) % 10 == ord(s[17]) - 48 else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # A CURP has no separators to strip, so the value is used exactly as given.
    return value
# TESTS
def test_covers_worked_cases() -> None:
    expect("GODE561231HDFRRN0", ErrorKind.LENGTH)
    expect("0ODE561231HDFRRN00", ErrorKind.STRUCTURE)
    expect("GODE560231HDFRRN00", ErrorKind.DATE)
    expect("AODE561231HDFRRN00", ErrorKind.CHECKSUM)


def test_checks_sex_letter_and_enye() -> None:
    expect("GODE560229XDFRRN04", None)
    expect("GODE561231\u00d1DFRRN00", ErrorKind.STRUCTURE)
    expect("GODE561231ZDFRRN00", ErrorKind.STRUCTURE)
