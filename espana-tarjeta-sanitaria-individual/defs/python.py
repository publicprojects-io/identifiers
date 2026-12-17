# ==== espana-tarjeta-sanitaria-individual
def _validate_compact(s: str) -> ErrorKind | None:
    # Regional layouts differ, so only the character set is common: digits and upper-case
    # letters, else a Characters error.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    # digit is applied because no common one is published.
    return None if 8 <= len(s) <= 16 else ErrorKind.LENGTH
# TESTS
def test_covers_worked_cases() -> None:
    expect("00000000000000000000", ErrorKind.LENGTH)
