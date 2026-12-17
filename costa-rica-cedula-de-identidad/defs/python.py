# ==== costa-rica-cedula-de-identidad
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    # (else Length).
    shape = _check_digits(s, 9, 10)
    if shape is not None:
        return shape
    # Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    # with 0 has no place for its extra digit, so it is a Structure error.
    if len(s) == 10:
        if not s.startswith("0"):
            return ErrorKind.STRUCTURE
        s = s[1:]
    # The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    # is no check digit to apply.
    return ErrorKind.STRUCTURE if s.startswith("0") else None


def _compact_unchecked(value: str) -> str:
    # Trim white space as Rust's str::trim does (the Unicode White_Space set). Python's
    # default str.strip would also remove U+001C to U+001F, so the exact set is passed.
    trimmed = value.strip(
        "\t\n\v\f\r \x85\xa0\u1680\u2000\u2001\u2002\u2003\u2004\u2005\u2006\u2007\u2008"
        "\u2009\u200a\u2028\u2029\u202f\u205f\u3000"
    )
    # Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    parts = trimmed.split("-")
    # Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    # at most four digits each (the leading zeros are often omitted when written).
    if (
        len(parts) == 3
        and all(_is_digits(p) for p in parts)
        and len(parts[0]) == 1
        and len(parts[1]) <= 4
        and len(parts[2]) <= 4
    ):
        # Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return parts[0] + parts[1].rjust(4, "0") + parts[2].rjust(4, "0")
    # Any other written form: just remove separators and let the validator judge it.
    return _strip_separators(value)
# TESTS
def test_reads_the_dashed_form() -> None:
    # The dashed form with short parts is zero-padded to nine digits.
    assert compact("1-613-584") == "106130584"
    # That padded form is then accepted.
    expect("1-613-584", None)
    # Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    assert compact("\u00a01-613-584\u3000") == "106130584"
    expect("\u00a01-613-584\u3000", None)
    expect("\u001c1-613-584", ErrorKind.CHARACTERS)
    # The ten-digit form with a leading zero is accepted.
    expect("0106130584", None)
    # After the leading zero is dropped, province 0 remains, which does not exist.
    expect("0006130584", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("10613058", ErrorKind.LENGTH)
