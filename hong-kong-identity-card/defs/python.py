# ==== hong-kong-identity-card
def _validate_compact(s: str) -> ErrorKind | None:
    # Only upper-case letters and digits remain once separators and brackets are removed.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The number of leading letters: one for most cards, two for some later series.
    letters = 0
    while letters < len(s) and "A" <= s[letters] <= "Z":
        letters += 1
    # The layout: one or two letters, then six digits, then the check character (a digit or
    # A for the value 10), so the total length is the letter count plus seven.
    shape = (
        1 <= letters <= 2
        and len(s) == letters + 7
        and _is_digits(s[letters : letters + 6])
        and ("0" <= s[-1] <= "9" or s[-1] == "A")
    )
    # At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if not shape:
        return ErrorKind.STRUCTURE if 8 <= len(s) <= 9 else ErrorKind.LENGTH
    # Letter values: A is 10 through Z at 35.
    def letter(c: str) -> int:
        return ord(c) - 65 + 10

    # The checksum always uses two letter slots. With one letter the empty first slot counts
    # as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    # letter.
    values = [36 if letters == 1 else letter(s[0]), letter(s[letters - 1])]
    # Then the six digits, giving eight values in all.
    values.extend(_digits_of(s[letters : letters + 6]))
    # The eight values are weighted 9 down to 2 from the left.
    total = _weighted_sum(values, [9, 8, 7, 6, 5, 4, 3, 2])
    # The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    # 1 to 9 are written as that digit.
    n = 11 - total % 11
    expected = "0" if n == 11 else "A" if n == 10 else chr(48 + n)
    # The computed character must equal the last character, else Checksum.
    return None if expected == s[-1] else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Remove the usual separators, then the brackets printed around the check digit, so
    # "A123456(3)" becomes "A1234563".
    return _strip_separators(value).replace("(", "").replace(")", "")
# TESTS
def test_checks_one_and_two_letter_prefixes() -> None:
    expect("A123456(3)", None)
    expect("AB123402(A)", None)
    expect("A123404(0)", None)
    expect("ABC12345(6)", ErrorKind.STRUCTURE)
    expect("A123456(B)", ErrorKind.STRUCTURE)
    expect("A123456(4)", ErrorKind.CHECKSUM)
