# ==== nhs-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits are allowed (else Characters), and exactly ten of them (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    d = _digits_of(s)
    # Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    # and keep the remainder modulo 11; the tenth digit is not weighted.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    check = 0 if remainder == 0 else 11 - remainder
    # A check of 10 cannot be written as one digit, so such numbers are never issued; any
    # other mismatch with the tenth digit is a typing error. Both report Checksum.
    if check == 10 or check != d[9]:
        return ErrorKind.CHECKSUM
    # All rules passed.
    return None
# TESTS
def test_checks_modulus11_and_unissued_ten() -> None:
    expect("9434765080", None)
    expect("9434765030", ErrorKind.CHECKSUM)
    expect("9434765918", ErrorKind.CHECKSUM)

# ==== alba-community-health-index
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten of them (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    # century, so only a month/day pair that exists in some year (29 February included) is
    # required; anything else is reported as Date.
    if not _is_month_day(_field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Digit values: d[0:6] date, d[6:8] serial, d[8] sex (odd male, even female), d[9] check.
    d = _digits_of(s)
    # Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # 11 minus the remainder, with 11 written as 0.
    check = 0 if remainder == 0 else 11 - remainder
    # A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if check == 10 or check != d[9]:
        return ErrorKind.CHECKSUM
    # Date and check digit are both valid.
    return None
# TESTS
def test_rejects_wrong_check_and_bad_date() -> None:
    # The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    expect("0101801239", ErrorKind.CHECKSUM)
    # Day 32 does not exist in any month, so the date rule fires before the checksum.
    expect("3201801238", ErrorKind.DATE)
    # Nine digits is one short of the required ten.
    expect("010101001", ErrorKind.LENGTH)

# ==== belgique-numero-de-registre-national
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    month = _field(s[2:4])
    day = _field(s[4:6])
    # Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    # people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    # month, giving 20-32 or 40-52. Any other month value is a Date error.
    if month > 12 and not 20 <= month <= 32 and not 40 <= month <= 52:
        return ErrorKind.DATE
    # The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    # against a calendar because of these placeholder values.
    if day > 31:
        return ErrorKind.DATE
    # Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    # which is a Structure error rather than a date or checksum problem.
    if _field(s[6:9]) == 0:
        return ErrorKind.STRUCTURE
    # Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    check = _number(s[9:])
    base = _number(s[:9])

    # The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    def expected(n: int) -> int:
        return 97 - (n % 97)

    # For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    # is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    # number is valid if either form matches; neither matching is a Checksum error.
    if check == expected(base) or check == expected(2_000_000_000 + base):
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("20.01.01-001.37", None)


def test_checks_century_bis_months_and_serial() -> None:
    expect("00.01.01-001.05", None)
    expect("85.27.30-033.71", None)
    expect("85.47.30-033.17", None)
    expect("85.00.00-001.38", None)
    expect("85.13.01-001.00", ErrorKind.DATE)
    expect("85.07.30-000.61", ErrorKind.STRUCTURE)
    expect("85.07.30-033.29", ErrorKind.CHECKSUM)

# ==== sverige-personnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), ten or twelve of them (else Length).
    shape = _check_digits(s, 10, 12)
    if shape is not None:
        return shape
    # The twelve-digit form only adds the two century digits in front, so dropping them gives
    # the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    ten = s[2:] if len(s) == 12 else s
    # In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    mm = _field(ten[2:4])
    dd = _field(ten[4:6])
    # A samordningsnummer (coordination number, for people not registered as residents)
    # adds 60 to the day of birth; subtract it to recover the real day.
    if dd > 60:
        dd -= 60
    # With a four-digit year the full calendar date can be checked, leap years included.
    # With only YY the century is unknown, so just the month and day ranges are checked.
    if len(s) == 12:
        date_ok = _is_calendar_date(_field(s[0:4]), mm, dd)
    else:
        date_ok = 1 <= mm <= 12 and 1 <= dd <= 31
    # An impossible date is reported as Date.
    if not date_ok:
        return ErrorKind.DATE
    # The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    # ten digits; the century digits of the long form are not part of it.
    return None if _luhn_valid(ten) else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Remove the usual separators, and also "+", which in the printed form replaces "-" for
    # people aged 100 or more and so carries no information the digits need.
    return _strip_separators(value).replace("+", "")
# TESTS
def test_checks_plus_coordination_and_leap_years() -> None:
    expect("811218+9876", None)
    expect("811278-9873", None)
    expect("20000229-2399", None)
    expect("19000229-2399", ErrorKind.DATE)
    expect("19811218-9877", ErrorKind.CHECKSUM)

# ==== polska-pesel
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0:6] date, d[6:10] serial (d[9] even for women), d[10] check digit.
    d = _digits_of(s)
    # Positions 1-2 are the year within the century.
    yy = _field(s[0:2])
    # Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    month_field = _field(s[2:4])
    # Positions 5-6 are the day.
    dd = _field(s[4:6])
    # Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    # 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    # encode any century, so it is a Date error.
    block = month_field // 20
    if block == 0:
        century = 1900
    elif block == 1:
        century = 2000
    elif block == 2:
        century = 2100
    elif block == 3:
        century = 2200
    elif block == 4:
        century = 1800
    else:
        return ErrorKind.DATE
    # With the century known, the real month is the remainder and the full date must exist
    # (leap years included); otherwise Date.
    if not _is_calendar_date(century + yy, month_field % 20, dd):
        return ErrorKind.DATE
    # Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    # weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    check = (10 - _weighted_sum(d, [1, 3, 7, 9, 1, 3, 7, 9, 1, 3]) % 10) % 10
    # The eleventh digit must equal it; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_checks_century_offsets_and_leap_years() -> None:
    expect("99810100006", None)
    expect("00222900009", None)
    expect("00610100006", None)
    expect("00422900009", ErrorKind.DATE)
    expect("44051401358", ErrorKind.CHECKSUM)

# ==== schweiz-ahv-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    # Switzerland; any other prefix is not an AHV number (Structure).
    if not s.startswith("756"):
        return ErrorKind.STRUCTURE
    # Digit values: d[0:3] country prefix, d[3:12] the person's number, d[12] check digit.
    d = _digits_of(s)
    # EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    # ... (even index weight 1, odd index weight 3) and added up.
    total = sum(n * (1 if i % 2 == 0 else 3) for i, n in enumerate(d[:12]))
    # The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    # a mismatch with the thirteenth digit is Checksum.
    return None if (10 - total % 10) % 10 == d[12] else ErrorKind.CHECKSUM
# TESTS
def test_checks_country_prefix_and_ean13() -> None:
    expect("756.9217.0706.00", None)
    expect("755.9217.0769.85", ErrorKind.STRUCTURE)
    expect("756.9217.0769.84", ErrorKind.CHECKSUM)

# ==== france-numero-d-identification-au-repertoire
def _validate_compact(s: str) -> ErrorKind | None:
    # The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    # including lower case, or an empty string, is a Characters error.
    if s == "" or not all("0" <= c <= "9" or c in ("A", "B") for c in s):
        return ErrorKind.CHARACTERS
    # Thirteen-character body plus a two-digit key.
    if len(s) != 15:
        return ErrorKind.LENGTH
    # Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    # 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    # may hold a letter.
    department = s[5:7]
    # Everything before and after the department must be digits, and the department itself
    # either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (
        not _is_digits(s[:5])
        or not (_is_digits(department) or department in ("2A", "2B"))
        or not _is_digits(s[7:])
    ):
        return ErrorKind.STRUCTURE
    # For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    # whole island was department 20), turning the body into a plain 13-digit number.
    body = s[:13].replace("2A", "19").replace("2B", "18")
    # The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    # taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    if 97 - _modulo(body, 97) == _number(s[13:]):
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("A55081416802538", ErrorKind.STRUCTURE)
    expect("055081416802538", ErrorKind.CHECKSUM)

# ==== turkiye-tc-kimlik-numarasi
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Numbers are never issued with a leading zero (Structure).
    if s.startswith("0"):
        return ErrorKind.STRUCTURE
    # Digit values (Python integers are signed, so the first check may go negative).
    d = _digits_of(s)
    # Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    odd = d[0] + d[2] + d[4] + d[6] + d[8]
    # Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    even = d[1] + d[3] + d[5] + d[7]
    # First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    # Python's % keeps the result in 0..10 even when the difference is negative.
    if (odd * 7 - even) % 10 != d[9]:
        return ErrorKind.CHECKSUM
    # Second check digit (position 11): the last digit of the sum of the first ten digits.
    return None if sum(d[:10]) % 10 == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("00000000146", ErrorKind.STRUCTURE)
    expect("20000000146", ErrorKind.CHECKSUM)

# ==== bulgaria-edinen-grazhdanski-nomer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:6] date, d[6:9] serial (d[8] even for men, odd for women), d[9] check.
    d = _digits_of(s)
    # Positions 1-2 are the year within the century.
    yy = _field(s[0:2])
    # Positions 3-4 are the month plus a century offset.
    month_field = _field(s[2:4])
    # 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    # offset gives the real month; out-of-range values are caught by the date check below.
    if month_field > 40:
        century, month = 2000, month_field - 40
    elif month_field > 20:
        century, month = 1800, month_field - 20
    else:
        century, month = 1900, month_field
    # Positions 5-6 are the day; the full date must exist in that year (else Date).
    if not _is_calendar_date(century + yy, month, _field(s[4:6])):
        return ErrorKind.DATE
    # Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    # modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    # written as 0 (the extra modulo 10 does exactly that).
    check = _weighted_sum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10
    # The tenth digit must match; otherwise Checksum.
    return None if check == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_checks_century_months_and_remainder_ten() -> None:
    expect("9921010012", None)
    expect("0042290016", None)
    expect("7501010010", None)
    expect("0022290016", ErrorKind.DATE)
    expect("7523169264", ErrorKind.CHECKSUM)

# ==== norge-fodselsnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0:6] date, d[6:9] individual number, d[9] and d[10] check digits.
    d = _digits_of(s)
    # Positions 1-2 are the day and 3-4 the month of birth.
    day = _field(s[0:2])
    month = _field(s[2:4])
    # A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    # to the day; remove it to get the real day.
    if day > 40:
        day -= 40
    # An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if month > 40:
        month -= 40
    # Positions 5-6 are the year within the century.
    yy = _field(s[4:6])
    # Positions 7-9 are the individual number; its range, together with the year, fixes the
    # century of birth.
    serial = _field(s[6:9])
    # Allocation rules:
    #   000-499 -> 1900-1999
    #   500-749 with year 54-99 -> 1854-1899
    #   900-999 with year 40-99 -> 1940-1999
    #   500-999 with year 00-39 -> 2000-2039
    # Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    # birth year cannot be determined and the number is reported as Date.
    if serial < 500:
        century = 1900
    elif serial < 750 and yy >= 54:
        century = 1800
    elif serial >= 900 and yy >= 40:
        century = 1900
    elif yy < 40:
        century = 2000
    else:
        return ErrorKind.DATE
    # The resulting full date must exist, leap years included (else Date).
    if not _is_calendar_date(century + yy, month, day):
        return ErrorKind.DATE

    # Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    # written as 0. A result of 10 is kept as 10 so it can be rejected below.
    def k(weights: list[int]) -> int:
        n = 11 - _weighted_sum(d, weights) % 11
        return 0 if n == 11 else n

    # The first check digit (position 10) covers the nine date and individual digits.
    k1 = k([3, 7, 6, 1, 8, 9, 4, 5, 2])
    # The second check digit (position 11) covers those nine plus the first check digit.
    k2 = k([5, 4, 3, 2, 7, 6, 5, 4, 3, 2])
    # Both must match their positions, and neither may be 10, because individual numbers
    # that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if k1 == d[9] and k2 == d[10] and k1 != 10 and k2 != 10:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("81010750160", ErrorKind.DATE)
    expect("11010750160", ErrorKind.CHECKSUM)

# ==== eesti-isikukood
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0] century and sex, d[1:7] YYMMDD, d[7:10] serial, d[10] check.
    d = _digits_of(s)
    # The first digit is 1-8: odd for men, even for women, with each pair naming a century
    # (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if not 1 <= d[0] <= 8:
        return ErrorKind.STRUCTURE
    # Map each pair of first digits to its century: (d - 1) // 2 is 0, 1, 2 or 3.
    century = 1800 + (d[0] - 1) // 2 * 100
    # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[1:3]), _field(s[3:5]), _field(s[5:7])):
        return ErrorKind.DATE
    # The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return None if _baltic_check(d) == d[10] else ErrorKind.CHECKSUM


def _baltic_check(d: list[int]) -> int:
    """The Estonian and Lithuanian check digit over the first ten digits of ``d``: the weighted
    sum with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a single
    digit), a second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well, the
    check is 0."""
    # First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    check = _weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11
    # A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    # (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if check == 10:
        check = _weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11
        # If the second pass also gives 10, the check digit is defined as 0.
        if check == 10:
            check = 0
    # The resulting single digit, 0 to 9.
    return check
# TESTS
def test_checks_two_pass_modulus11_and_century() -> None:
    expect("50002290013", None)
    expect("37605030064", None)
    expect("30001010060", None)
    expect("97605030299", ErrorKind.STRUCTURE)
    expect("10002290013", ErrorKind.DATE)
    expect("37605030290", ErrorKind.CHECKSUM)

# ==== rodne-cislo
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    shape = _check_digits(s, 9, 10)
    if shape is not None:
        return shape
    # Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    yy = _field(s[0:2])
    month = _field(s[2:4])
    day = _field(s[4:6])
    # The nine-digit form was only issued before 1954; a nine-digit number with a year of
    # 54 or above is not a shape that exists (Structure).
    if len(s) == 9 and yy >= 54:
        return ErrorKind.STRUCTURE
    # Women have 50 added to the month; remove it.
    if month > 50:
        month -= 50
    # Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    # remove that too (a woman's month can thus be 71-82).
    if month > 20:
        month -= 20
    # Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    # the 2000s; everything else is from the 1900s.
    year = 2000 + yy if len(s) == 10 and yy < 54 else 1900 + yy
    # The full date must exist in that year (else Date).
    if not _is_calendar_date(year, month, day):
        return ErrorKind.DATE
    # The old nine-digit numbers have no check digit, so a valid date is all there is.
    if len(s) == 9:
        return None
    # Positions 1-9 and the check digit in position 10.
    first9 = _number(s[:9])
    check = _number(s[9:])
    # The check digit makes the whole ten-digit number divisible by 11. When the first nine
    # modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    # a check of 0 instead. Neither case holding is a Checksum error.
    if _number(s) % 11 == 0 or (first9 % 11 == 10 and check == 0):
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_nine_digit_overflow_month_and_mod11() -> None:
    expect("530101/123", None)
    expect("540101/123", ErrorKind.STRUCTURE)
    expect("047101/0012", None)
    expect("800101/0040", None)
    expect("010229/0016", ErrorKind.DATE)
    expect("736028/5164", ErrorKind.CHECKSUM)

# ==== magyarorszag-taj-szam
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly nine (else Length).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digit values: d[0:8] the serial, d[8] the check digit.
    d = _digits_of(s)
    # Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    # must equal the ninth digit, otherwise Checksum.
    if _weighted_sum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8]:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_alternating_three_seven_weights() -> None:
    expect("111 111 110", None)
    expect("123 456 788", None)
    expect("111 111 111", ErrorKind.CHECKSUM)

# ==== rossiya-snils
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    total = _weighted_sum(_digits_of(s), [9, 8, 7, 6, 5, 4, 3, 2, 1])
    # The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    # modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    # or 101 both end up as 00 through this rule.
    if total < 100:
        check = total
    elif total % 101 == 100:
        check = 0
    else:
        check = total % 101
    # Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return None if check == _number(s[9:]) else ErrorKind.CHECKSUM
# TESTS
def test_checks_hundred_and_hundred_one_thresholds() -> None:
    expect("112-233-445 95", None)
    expect("22222207800", None)
    expect("22222207900", None)
    expect("99999999093", None)
    expect("22222207801", ErrorKind.CHECKSUM)

# ==== suomi-henkilotunnus
def _validate_compact(s: str) -> ErrorKind | None:
    # Expected shape: eleven characters; positions 1-6 digits (DDMMYY); position 7 a century
    # sign (+, -, A-F, or U-Y, the extra 1900s signs introduced in 2023); positions 8-10
    # digits (individual number); position 11 a digit or upper-case check character. The
    # ASCII test comes first, so after it len(s) is the byte length and s[i] a single byte.
    shape = (
        s.isascii()
        and len(s) == 11
        and _is_digits(s[0:6])
        and (s[6] in "+-" or "A" <= s[6] <= "F" or "U" <= s[6] <= "Y")
        and _is_digits(s[7:10])
        and ("0" <= s[10] <= "9" or "A" <= s[10] <= "Z")
    )
    # A string of the right length (in characters) has a wrong character somewhere, so it is
    # reported as Characters; any other length is Length.
    if not shape:
        return ErrorKind.CHARACTERS if len(s) == 11 else ErrorKind.LENGTH
    # The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    if s[6] == "+":
        century = 1800
    elif "A" <= s[6] <= "F":
        century = 2000
    else:
        century = 1900
    # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[4:6]), _field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    # even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    serial = _field(s[7:10])
    if not 2 <= serial <= 899:
        return ErrorKind.STRUCTURE
    # The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    # sign left out.
    n = _number(s[0:6] + s[7:10])
    # The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    # are left out because they are easily confused with other characters.
    table = "0123456789ABCDEFHJKLMNPRSTUVWXY"
    # The remainder modulo 31 picks the character (it is always below 31).
    # Position 11 must be that character; otherwise Checksum.
    return None if table[n % 31] == s[10] else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    return value.replace(" ", "")
# TESTS
def test_covers_prose_example() -> None:
    expect("311280-888Y", None)


def test_checks_century_signs_serial_and_leap_year() -> None:
    expect("131052+308T", None)
    expect("131052U308T", None)
    expect("290200A002C", None)
    expect("290200+002C", ErrorKind.DATE)
    expect("131052-001B", ErrorKind.STRUCTURE)
    expect("131052-900T", ErrorKind.STRUCTURE)
    expect("131052-308A", ErrorKind.CHECKSUM)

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

# ==== portugal-numero-de-identificacao-fiscal
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly nine (else Length).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digit values: d[0:8] the number, d[8] the check digit.
    d = _digits_of(s)
    # Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    # remainder modulo 11, so 1 to 11.
    check = 11 - _weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    # must match; otherwise Checksum.
    return None if (0 if check >= 10 else check) == d[8] else ErrorKind.CHECKSUM
# TESTS
def test_checks_ten_and_eleven_map_to_zero() -> None:
    expect("123456789", None)
    expect("200000080", None)
    expect("200000020", None)
    expect("123456780", ErrorKind.CHECKSUM)

# ==== latvija-personas-kods
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # New-style codes start with 32 and are otherwise random: no date and no check digit,
    # so nothing more can be verified.
    if s.startswith("32"):
        return None
    # Digit values: d[0:6] DDMMYY, d[6] century, d[7:10] serial, d[10] check digit.
    d = _digits_of(s)
    # Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if d[6] > 2:
        return ErrorKind.STRUCTURE
    # 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    century = 1800 + d[6] * 100
    # Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[4:6]), _field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    # weights 1 6 3 7 9 10 5 8 4 2; it is subtracted next.
    total = _weighted_sum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2])
    # The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    # The sum is at most 9 * 55 = 495, so 1101 - sum is positive.
    check = (1101 - total) % 11 % 10
    # The eleventh digit must match; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_checks_modern_prefix_and_legacy_century() -> None:
    expect("32009999999", None)
    expect("290200-20017", None)
    expect("290200-00017", ErrorKind.DATE)
    expect("161175-39997", ErrorKind.STRUCTURE)
    expect("161175-19998", ErrorKind.CHECKSUM)

# ==== lietuva-asmens-kodas
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0] century and sex, d[1:7] YYMMDD, d[7:10] serial, d[10] check.
    d = _digits_of(s)
    # The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if not 1 <= d[0] <= 6:
        return ErrorKind.STRUCTURE
    # 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) // 2 is 0, 1 or 2.
    century = 1800 + (d[0] - 1) // 2 * 100
    # Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[1:3]), _field(s[3:5]), _field(s[5:7])):
        return ErrorKind.DATE
    # First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    check = _weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11
    # A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if check == 10:
        check = _weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11
        # If that is 10 as well, the check digit is 0.
        if check == 10:
            check = 0
    # The eleventh digit must match; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("03309240064", ErrorKind.STRUCTURE)
    expect("33319240064", ErrorKind.DATE)
    expect("13309240064", ErrorKind.CHECKSUM)

# ==== hrvatska-osobni-identifikacijski-broj
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly eleven (else Length).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digit values: d[0:10] the random number, d[10] the check digit. The OIB carries no
    # date or other meaning, so the check is the only rule.
    d = _digits_of(s)
    # ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    # 10 (with 0 replaced by 10), then double modulo 11.
    a = 10
    for n in d[:10]:
        # Add the digit modulo 10.
        a = (a + n) % 10
        # Use 10 instead of 0, so the doubling below never collapses to 0.
        if a == 0:
            a = 10
        # Double modulo 11.
        a = a * 2 % 11
    # The check digit is 11 minus the final value, with 10 written as 0.
    check = 0 if 11 - a == 10 else 11 - a
    # The eleventh digit must match; otherwise Checksum.
    return None if check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_checks_iso7064_mod_11_10() -> None:
    expect("69435151530", None)
    expect("10000000000", None)
    expect("69435151531", ErrorKind.CHECKSUM)

# ==== slovenija-emso
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Digit values: d[0:7] DDMMYYY, d[7:9] region, d[9:12] serial, d[12] check digit.
    d = _digits_of(s)
    # Positions 5-7 are the last three digits of the year of birth.
    yyy = _field(s[4:7])
    # Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    # is 1976).
    year = 2000 + yyy if yyy < 100 else 1000 + yyy
    # Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if not _is_calendar_date(year, _field(s[2:4]), _field(s[0:2])):
        return ErrorKind.DATE
    # Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    # minus the remainder modulo 11, with 11 written as 0.
    check = 11 - _weighted_sum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    if check == 11:
        check = 0
    # A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    # thirteenth digit must match. Both failures are Checksum.
    return None if check != 10 and check == d[12] else ErrorKind.CHECKSUM
# TESTS
def test_checks_millennium_year_and_unissued_ten() -> None:
    expect("2902000500004", None)
    expect("0101006500030", None)
    expect("0101006500090", ErrorKind.CHECKSUM)
    expect("2902900500004", ErrorKind.DATE)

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

# ==== osterreich-sozialversicherungsnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:3] serial, d[3] check digit, d[4:10] DDMMYY.
    d = _digits_of(s)
    # Serial numbers never start with 0 (Structure).
    if d[0] == 0:
        return ErrorKind.STRUCTURE
    # Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    # pair only needs to exist in some year, 29 February included (else Date).
    if not _is_month_day(_field(s[6:8]), _field(s[4:6])):
        return ErrorKind.DATE
    # Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    # 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    remainder = _weighted_sum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11
    # A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    # otherwise the fourth digit must match. Both failures are Checksum.
    return None if remainder != 10 and remainder == d[3] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0237010180", ErrorKind.STRUCTURE)

# ==== island-kennitala
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:6] DDMMYY, d[6:8] random, d[8] check digit, d[9] century.
    d = _digits_of(s)
    # The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    # value is not used (Structure).
    if d[9] == 8:
        century = 1800
    elif d[9] == 9:
        century = 1900
    elif d[9] == 0:
        century = 2000
    else:
        return ErrorKind.STRUCTURE
    # Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    day = _field(s[0:2])
    # Remove the organisation offset to get the real day.
    if day > 40:
        day -= 40
    # Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if not _is_calendar_date(century + _field(s[4:6]), _field(s[2:4]), day):
        return ErrorKind.DATE
    # Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    # remainder modulo 11, with 11 written as 0.
    check = 11 - _weighted_sum(d, [3, 2, 7, 6, 5, 4, 3, 2]) % 11
    if check == 11:
        check = 0
    # A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    return None if check != 10 and check == d[8] else ErrorKind.CHECKSUM
# TESTS
def test_checks_organisation_day_century_and_ten() -> None:
    expect("5201740019", None)
    expect("2902000080", None)
    expect("1201740709", ErrorKind.CHECKSUM)
    expect("1201743391", ErrorKind.STRUCTURE)
    expect("2902000088", ErrorKind.DATE)

# ==== deutschland-krankenversichertennummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Always ten characters (else Length).
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    # A letter elsewhere or a digit in front is Structure.
    if not "A" <= s[0] <= "Z" or not _is_digits(s[1:]):
        return ErrorKind.STRUCTURE
    # The letter's place in the alphabet, 1 (A) to 26 (Z).
    position = ord(s[0]) - 65 + 1
    # Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    digits = [position // 10, position % 10]
    # ... followed by the eight serial digits, giving the ten digits that are checked.
    digits.extend(_digits_of(s[1:9]))
    # Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    # doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    total = 0
    for i, n in enumerate(digits):
        product = n * (1 if i % 2 == 0 else 2)
        total += product // 10 + product % 10
    # The last digit of the sum is the check digit in position 10 (else Checksum).
    return None if total % 10 == ord(s[9]) - 48 else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0123456780", ErrorKind.STRUCTURE)

# ==== polska-numer-identyfikacji-podatkowej
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Digit values: d[0:3] tax office code, d[3:9] serial, d[9] check digit.
    d = _digits_of(s)
    # The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    remainder = _weighted_sum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11
    # The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    # issued. A mismatch or a 10 is Checksum.
    return None if remainder != 10 and remainder == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0234563218", ErrorKind.CHECKSUM)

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

# ==== danmark-personnummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly ten (else Length).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Positions 5-6 are the year within the century.
    yy = _field(s[4:6])
    # Position 7, the first of the four serial digits, encodes the century.
    d7 = _field(s[6:7])
    # CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    # 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    if d7 <= 3:
        century = 1900
    elif d7 in (4, 9):
        century = 2000 if yy <= 36 else 1900
    else:
        century = 2000 if yy <= 57 else 1800
    # Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    # (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    # no checksum is enforced.
    if _is_calendar_date(century + yy, _field(s[2:4]), _field(s[0:2])):
        return None
    return ErrorKind.DATE
# TESTS
def test_checks_seventh_digit_century_matrix() -> None:
    expect("290200-4000", None)
    expect("290200-0000", ErrorKind.DATE)
    expect("290258-5000", ErrorKind.DATE)
    expect("290240-9000", None)

# ==== espana-codigo-de-identificacion-fiscal
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (else Characters).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Eight digits plus one letter: nine characters (else Length).
    if len(s) != 9:
        return ErrorKind.LENGTH
    # Positions 1-8 must be digits and position 9 a letter (else Structure).
    if not _is_digits(s[:8]) or not "A" <= s[8] <= "Z":
        return ErrorKind.STRUCTURE
    # The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    # I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    table = "TRWAGMYFPDXBNJZSQVHLCKE"
    # The eight-digit number modulo 23 picks the letter (always below 23).
    # Position 9 must be that letter; otherwise Checksum.
    return None if table[_number(s[:8]) % 23] == s[8] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("99111222J", None)
    expect("99111222M", ErrorKind.CHECKSUM)

# ==== nederland-burgerservice-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly nine (else Length).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digit values; Python integers are signed, and the last digit has a negative weight.
    d = _digits_of(s)
    # The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    # ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    total = _weighted_sum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1])
    # The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    # issued. Either failure is Checksum.
    return None if total % 11 == 0 and total != 0 else ErrorKind.CHECKSUM
# TESTS
def test_checks_elfproef_and_rejects_all_zeros() -> None:
    expect("111222333", None)
    expect("000000000", ErrorKind.CHECKSUM)
    expect("111222334", ErrorKind.CHECKSUM)

# ==== luxembourg-matricule
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits (else Characters), exactly thirteen (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    # date must exist (else Date).
    if not _is_calendar_date(_field(s[0:4]), _field(s[4:6]), _field(s[6:8])):
        return ErrorKind.DATE
    # Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    # together must pass the Luhn test.
    luhn = _luhn_valid(s[:12])
    # Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    # digit), so it is tested on those eleven followed by the last digit.
    verhoeff = _verhoeff_valid(s[:11] + s[12:])
    # Both check digits must hold; either failing is Checksum.
    return None if luhn and verhoeff else ErrorKind.CHECKSUM
# TESTS
def test_rejects_each_check_digit() -> None:
    # The example with its Luhn digit (position 12) changed from 3 to 4.
    expect("1893120105742", ErrorKind.CHECKSUM)
    # The example with its Verhoeff digit (position 13) changed from 2 to 3.
    expect("1893120105733", ErrorKind.CHECKSUM)
    # Month 13 does not exist, so the date rule fires before either check digit.
    expect("1893130105732", ErrorKind.DATE)


def test_covers_worked_cases() -> None:
    expect("189312010573", ErrorKind.LENGTH)
