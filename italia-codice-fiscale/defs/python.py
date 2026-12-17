# ==== italia-codice-fiscale
def _validate_compact(s: str) -> ErrorKind | None:
    # Omocodia: when two people would get the same code, digits are replaced (from the right)
    # by these letters, L standing for 0, M for 1, ... V for 9.
    omocodia = "LMNPQRSTUV"
    # Month letters: A January, B February, C March, D April, E May, H June, L July,
    # M August, P September, R October, S November, T December.
    months = "ABCDEHLMPRST"
    # Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    # value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    # letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    # fixed by the decree that defines the code. Even positions use the plain value.
    odd = (1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23)
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Always sixteen characters (else Length).
    if len(s) != 16:
        return ErrorKind.LENGTH

    # A "numeric" position holds a digit or, after omocodia, its replacement letter.
    def numeric(c: str) -> bool:
        return "0" <= c <= "9" or c in omocodia

    def upper(c: str) -> bool:
        return "A" <= c <= "Z"

    # Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    # 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    # A letter where a number belongs, or vice versa, is a Structure error.
    shape = (
        all(upper(c) for c in s[:6])
        and numeric(s[6])
        and numeric(s[7])
        and upper(s[8])
        and numeric(s[9])
        and numeric(s[10])
        and upper(s[11])
        and all(numeric(c) for c in s[12:15])
        and upper(s[15])
    )
    if not shape:
        return ErrorKind.STRUCTURE

    # Read a numeric position back as its digit, undoing any omocodia replacement.
    def digit(c: str) -> int:
        i = omocodia.find(c)
        return i if i >= 0 else ord(c) - 48

    # Position 9 must be one of the twelve month letters; any other letter is Date.
    month = months.find(s[8])
    if month < 0:
        return ErrorKind.DATE
    # Positions 10-11 are the day of birth.
    day = digit(s[9]) * 10 + digit(s[10])
    # Women have 40 added to the day (41-71); remove it to get the real day.
    if day > 40:
        day -= 40
    # The year in positions 7-8 has no century, so the month (index + 1) and day only need
    # to exist in some year, 29 February included (else Date).
    if not _is_month_day(month + 1, day):
        return ErrorKind.DATE
    # Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    # through the odd table and even positions (index 1, 3, ...) at their plain value. The
    # check is computed on the characters as written, omocodia letters included.
    total = 0
    for i, c in enumerate(s[:15]):
        # A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        value = ord(c) - 48 if "0" <= c <= "9" else ord(c) - 65
        total += odd[value] if i % 2 == 0 else value
    # The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return None if ord(s[15]) - 65 == total % 26 else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.replace(" ", "")
# TESTS
def test_covers_worked_cases() -> None:
    expect("RSSMRA62B25E205I", None)
    expect("RSSMRA62B25E205Y", ErrorKind.CHECKSUM)


def test_checks_female_day_and_omocodia() -> None:
    expect("RSSMRA85T50A562W", None)
    expect("RSSMRA85T10A56NH", None)
    expect("RSSMRA85G10A562S", ErrorKind.DATE)
    expect("RSSMRA85B70A562S", ErrorKind.DATE)
    expect("RSSMRA85T101562S", ErrorKind.STRUCTURE)
