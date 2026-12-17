# ==== mongol-registriin-dugaar
def _validate_compact(s: str) -> ErrorKind | None:
    # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus O-bar and straight
    # U (written as escapes to keep the code ASCII).
    letters = (
        "\u0410\u0411\u0412\u0413\u0414\u0415\u0401\u0416\u0417\u0418\u0419\u041a"
        "\u041b\u041c\u041d\u041e\u04e8\u041f\u0420\u0421\u0422\u0423\u04ae\u0424"
        "\u0425\u0426\u0427\u0428\u0429\u042a\u042b\u042c\u042d\u042e\u042f"
    )

    # True when the character (one code point) is one of the 35 letters.
    def letter(c: str) -> bool:
        return c in letters

    # True when the character is an ASCII digit.
    def digit(c: str) -> bool:
        return "0" <= c <= "9"

    # A Python str is a sequence of code points, the twin of the Rust character list.
    # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    # fails too); anything else is Characters.
    if s == "" or not all(digit(c) or letter(c) for c in s):
        return ErrorKind.CHARACTERS
    # Two letters and eight digits: ten characters (not bytes), else Length.
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if not (letter(s[0]) and letter(s[1]) and all(digit(c) for c in s[2:])):
        return ErrorKind.STRUCTURE
    # The eight digits, now ASCII.
    d = s[2:]
    # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    month = _field(d[2:4])
    if month > 20:
        year, month = 2000 + _field(d[:2]), month - 20
    else:
        year = 1900 + _field(d[:2])
    # The birth date must be a real day, else Date. The control digit is not checked.
    return None if _is_calendar_date(year, month, _field(d[4:6])) else ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("\u0423\u04119001011", ErrorKind.LENGTH)
    expect("\u0423190010112", ErrorKind.STRUCTURE)
    expect("\u0423\u041190130112", ErrorKind.DATE)
    expect("\u04e8\u04ae02270934", None)
    expect("\u0443\u043190010112", ErrorKind.CHARACTERS)
    expect("UB90010112", ErrorKind.CHARACTERS)
