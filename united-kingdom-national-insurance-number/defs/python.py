# ==== united-kingdom-national-insurance-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if len(s) != 9:
        return ErrorKind.LENGTH

    # A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    # never used because they are easily misread.
    def first_ok(c: str) -> bool:
        return "A" <= c <= "Z" and c not in "DFIQUV"

    # Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    # digits. Position 9: the suffix A, B, C or D.
    shape = (
        first_ok(s[0])
        and first_ok(s[1])
        and s[1] != "O"
        and _is_digits(s[2:8])
        and "A" <= s[8] <= "D"
    )
    # Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    # (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if not shape or s[:2] in ("BG", "GB", "KN", "NK", "NT", "TN", "ZZ"):
        return ErrorKind.STRUCTURE
    # There is no check digit, so the shape is all that can be verified.
    return None
# TESTS
def test_covers_prose_example() -> None:
    expect("AB123456A", None)
