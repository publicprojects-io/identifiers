# ==== singapore-national-registration-identity-card
def _validate_compact(s: str) -> ErrorKind | None:
    # Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Prefix letter, seven digits and check letter: nine characters.
    if len(s) != 9:
        return ErrorKind.LENGTH
    first = s[0]
    # Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    # F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    # position 9 is a letter. Characters in the wrong places are Structure.
    if first not in "STFG" or not _is_digits(s[1:8]) or not "A" <= s[8] <= "Z":
        return ErrorKind.STRUCTURE
    # The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    # from the 1900s series (S and F) for the same seven digits.
    offset = 4 if first in "TG" else 0
    # The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    total = _weighted_sum(_digits_of(s[1:8]), [2, 7, 6, 5, 4, 3, 2]) + offset
    # The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    # (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    table = "JZIHGFEDCBA" if first in "ST" else "XWUTRQPNMLK"
    # The looked-up letter must equal the ninth character, else Checksum.
    return None if table[total % 11] == s[8] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("S1234567", ErrorKind.LENGTH)
    expect("01234567D", ErrorKind.STRUCTURE)
    expect("F1234567D", ErrorKind.CHECKSUM)
