# ==== romania-cod-numeric-personal
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Digit values: d[0] sex and century, d[1:7] YYMMDD, d[7:9] county, d[9:12] serial,
    # d[12] check digit.
    d = _digits_of(s)
    # The first digit is 1-9; 0 is never used (Structure).
    if d[0] == 0:
        return ErrorKind.STRUCTURE
    # Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    # Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    county = _field(s[7:9])
    if not (1 <= county <= 46 or county == 51 or county == 52):
        return ErrorKind.STRUCTURE
    # Positions 4-5 are the month and 6-7 the day of birth.
    month = _field(s[3:5])
    day = _field(s[5:7])
    # The first digit gives the century for citizens: odd for men, even for women, with
    # 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    # foreigners) the century is not encoded.
    century: int | None
    if d[0] in (1, 2):
        century = 1900
    elif d[0] in (3, 4):
        century = 1800
    elif d[0] in (5, 6):
        century = 2000
    else:
        century = None
    # With a known century the full date (year from positions 2-3) must exist; without one
    # the month and day only need to exist in some year, 29 February included.
    if century is not None:
        date_ok = _is_calendar_date(century + _field(s[1:3]), month, day)
    else:
        date_ok = _is_month_day(month, day)
    # An impossible date is reported as Date.
    if not date_ok:
        return ErrorKind.DATE
    # The check uses the fixed key 279146358279 as weights over the first twelve digits,
    # modulo 11.
    remainder = _weighted_sum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11
    # A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    # which must match position 13 (else Checksum).
    if (1 if remainder == 10 else remainder) == d[12]:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_counties_foreigners_and_remainder_ten() -> None:
    expect("5000229510010", None)
    expect("7990229010012", None)
    expect("1800101010041", None)
    expect("0800101221144", ErrorKind.STRUCTURE)
    expect("1800101471144", ErrorKind.STRUCTURE)
    expect("3000229010010", ErrorKind.DATE)
    expect("1800101221145", ErrorKind.CHECKSUM)
