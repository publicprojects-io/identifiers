# ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
def _validate_compact(s: str) -> ErrorKind | None:
    # Only upper-case letters and digits occur; anything else is Characters.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # One letter and nine digits: ten characters.
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Position 1 is the letter of the city or county of first registration. Position 2 is the
    # sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    # ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if not "A" <= s[0] <= "Z" or s[1] not in "1289" or not _is_digits(s[1:]):
        return ErrorKind.STRUCTURE
    # The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    # and sit out of alphabetical order, I=34 and O=35).
    letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO"
    # The two-digit code for the first letter (its index in that order plus 10).
    code = max(letters.find(s[0]), 0) + 10
    # The nine digits after the letter: sex digit, seven serial digits, check digit.
    d = _digits_of(s[1:])
    # Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    # eight digits, and 1 to the check digit d[8].
    total = code // 10 + code % 10 * 9 + _weighted_sum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8]
    # The total must be a multiple of 10, else Checksum.
    return None if total % 10 == 0 else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0123456789", ErrorKind.STRUCTURE)
    expect("B123456789", ErrorKind.CHECKSUM)
