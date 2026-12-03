# ==== canada-social-insurance-number
def _validate_compact(s: str) -> ErrorKind | None:
    # A SIN is exactly nine digits; anything else is Characters or Length.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    # nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_checks_luhn_digit() -> None:
    expect("046 454 286", None)
    expect("046 454 287", ErrorKind.CHECKSUM)

# ==== australia-tax-file-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    # position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    # total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if _weighted_sum(_digits_of(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 == 0:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_nine_digit_weights() -> None:
    expect("123 456 782", None)
    expect("123 456 78", ErrorKind.LENGTH)
    expect("123 456 783", ErrorKind.CHECKSUM)

# ==== bharat-aadhaar
def _validate_compact(s: str) -> ErrorKind | None:
    # An Aadhaar number is always twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    # issued, so it is reported as Structure.
    if s.startswith(("0", "1")):
        return ErrorKind.STRUCTURE
    # The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    # every swap of adjacent digits. A failure is reported as Checksum.
    return None if _verhoeff_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_rejects_a_leading_one_and_a_wrong_check() -> None:
    # A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    expect("1341 2341 2346", ErrorKind.STRUCTURE)
    # The example number with its last digit changed fails the Verhoeff check.
    expect("2341 2341 2345", ErrorKind.CHECKSUM)

# ==== chile-rol-unico-nacional
def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: every character but the last is a digit (the RUT body), and the last is
    # the check character, a digit or the letter K standing for the value 10. (A non-ASCII
    # character fails here, so from now on len(s) is the Rust byte length.)
    shape = (
        s != ""
        and all("0" <= c <= "9" for c in s[:-1])
        and ("0" <= s[-1] <= "9" or s[-1] == "K")
    )
    # Any other character (a lower-case k included) is reported as Characters.
    if not shape:
        return ErrorKind.CHARACTERS
    # The body has one to eight digits, so with the check character the length is 2 to 9.
    if not 2 <= len(s) <= 9:
        return ErrorKind.LENGTH
    # Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    # 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    total = sum(n * (2 + i % 6) for i, n in enumerate(reversed(_digits_of(s[:-1]))))
    # The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    # remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    n = 11 - total % 11
    expected = "0" if n == 11 else "K" if n == 10 else chr(48 + n)
    # The computed character must equal the last character as given, else Checksum.
    return None if expected == s[-1] else ErrorKind.CHECKSUM
# TESTS
def test_checks_short_body_and_k_or_zero_check() -> None:
    expect("1-9", None)
    expect("100008-K", None)
    expect("100002-0", None)
    expect("100008-k", ErrorKind.CHARACTERS)
    expect("12.345.678-0", ErrorKind.CHECKSUM)

# ==== uruguay-cedula-de-identidad
def _validate_compact(s: str) -> ErrorKind | None:
    # Older cédulas have six body digits and newer ones seven; with the check digit that is
    # seven or eight digits in all.
    shape = _check_digits(s, 7, 8)
    if shape is not None:
        return shape
    # The body is everything but the last (check) digit.
    body = _digits_of(s[:-1])
    # A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    while len(body) < 7:
        body.insert(0, 0)
    # The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    # % 10 turns a result of 10 into 0.
    check = (10 - _weighted_sum(body, [2, 9, 8, 7, 6, 3, 4]) % 10) % 10
    # Compare with the last digit as given; a mismatch is Checksum.
    return None if check == _number(s[-1:]) else ErrorKind.CHECKSUM
# TESTS
def test_checks_six_and_seven_digit_bodies() -> None:
    expect("1.234.567-2", None)
    expect("123.456-1", None)
    expect("123.456-2", ErrorKind.CHECKSUM)

# ==== ecuador-cedula-de-identidad
def _validate_compact(s: str) -> ErrorKind | None:
    # A cédula is exactly ten digits.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    # Ecuadorians registered abroad.
    province = _field(s[0:2])
    # Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    # the RUC numbering). A bad province or third digit is reported as Structure.
    if not (1 <= province <= 24 or province == 30) or d[2] > 5:
        return ErrorKind.STRUCTURE
    # Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    # A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    total = 0
    for i, n in enumerate(d[:9]):
        # Even positions (first, third, ...) are doubled; odd positions are kept.
        product = n * (2 if i % 2 == 0 else 1)
        # Reduce a product of 10 to 18 to its digit sum.
        total += product - 9 if product > 9 else product
    # The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return None if (10 - total % 10) % 10 == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_checks_province_abroad_and_person_digit() -> None:
    expect("1710034065", None)
    expect("3010034068", None)
    expect("2510034065", ErrorKind.STRUCTURE)
    expect("1760034065", ErrorKind.STRUCTURE)
    expect("1710034066", ErrorKind.CHECKSUM)

# ==== argentina-codigo-unico-de-identificacion-laboral
def _validate_compact(s: str) -> ErrorKind | None:
    # A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    # yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if s[:2] not in ("20", "23", "24", "27", "30", "33", "34"):
        return ErrorKind.STRUCTURE
    d = _digits_of(s)
    # Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    # before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    n = 11 - _weighted_sum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11
    check = 0 if n == 11 else n
    # A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    # 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return None if check != 10 and check == d[10] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("2012345678", ErrorKind.LENGTH)
    expect("00123456786", ErrorKind.STRUCTURE)
    expect("30123456786", ErrorKind.CHECKSUM)

# ==== mexico-clave-unica-de-registro-de-poblacion
def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    # else (lower case, spaces, punctuation) is Characters.
    if s == "" or not all("0" <= c <= "9" or "A" <= c <= "Z" or c == "Ñ" for c in s):
        return ErrorKind.CHARACTERS
    # Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters;
    # a Python str counts characters (code points), so len(s) is the Rust chars().count().
    if len(s) != 18:
        return ErrorKind.LENGTH
    # RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    # real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if "Ñ" in s:
        return ErrorKind.STRUCTURE
    # Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    # 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    # consonants of the names (five letters together), 17 a digit or letter that tells apart
    # people with the same data (and marks the century), 18 the check digit.
    shape = (
        _is_upper(s[0:4])
        and _is_digits(s[4:10])
        and s[10] in "HMX"
        and _is_upper(s[11:16])
        and _is_upper_alnum(s[16:17])
        and "0" <= s[17] <= "9"
    )
    # A character of the right kind in the wrong place is Structure.
    if not shape:
        return ErrorKind.STRUCTURE
    # Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    # here, so 29 February is accepted for any year; an impossible day is Date.
    if not _is_month_day(_field(s[6:8]), _field(s[8:10])):
        return ErrorKind.DATE
    # Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    # 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    def value(c: str) -> int:
        if "0" <= c <= "9":
            return ord(c) - 48
        if "A" <= c <= "N":
            return ord(c) - 65 + 10
        return ord(c) - 65 + 11

    # The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    total = sum(value(c) * (18 - i) for i, c in enumerate(s[:17]))
    # The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return None if (10 - total % 10) % 10 == ord(s[17]) - 48 else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # A CURP has no separators to strip, so the value is used exactly as given.
    return value
# TESTS
def test_covers_worked_cases() -> None:
    expect("GODE561231HDFRRN0", ErrorKind.LENGTH)
    expect("0ODE561231HDFRRN00", ErrorKind.STRUCTURE)
    expect("GODE560231HDFRRN00", ErrorKind.DATE)
    expect("AODE561231HDFRRN00", ErrorKind.CHECKSUM)


def test_checks_sex_letter_and_enye() -> None:
    expect("GODE560229XDFRRN04", None)
    expect("GODE561231\u00d1DFRRN00", ErrorKind.STRUCTURE)
    expect("GODE561231ZDFRRN00", ErrorKind.STRUCTURE)

# ==== south-africa-identity-number
def _validate_compact(s: str) -> ErrorKind | None:
    # A South African ID number is thirteen digits.
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    # is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if not _is_month_day(_field(s[2:4]), _field(s[4:6])):
        return ErrorKind.DATE
    # Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    # Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if s[10] not in ("0", "1"):
        return ErrorKind.STRUCTURE
    # Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    # check over the whole number; failure is Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("8001015009287", ErrorKind.STRUCTURE)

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

# ==== nihon-kojin-bango
def _validate_compact(s: str) -> ErrorKind | None:
    # An Individual Number (My Number) is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # The first eleven digits, read from the right (the digit next to the check first), are
    # weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    total = _weighted_sum(_digits_of(s[:11])[::-1], [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6])
    remainder = total % 11
    # Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    check = 0 if remainder <= 1 else 11 - remainder
    # The twelfth digit must equal the computed check, else Checksum.
    return None if check == _number(s[11:]) else ErrorKind.CHECKSUM
# TESTS
def test_checks_remainders_zero_and_one() -> None:
    expect("1234 5678 9018", None)
    expect("100000000080", None)
    expect("100000000030", None)
    expect("1234 5678 9019", ErrorKind.CHECKSUM)

# ==== zhongguo-jumin-shenfenzheng-haoma
def _validate_compact(s: str) -> ErrorKind | None:
    # Character set: all digits, except that the last character (the check) may be X, which
    # stands for the value 10. Lower-case x or any other character is Characters. (A non-ASCII
    # character fails here, so from now on len(s) is the Rust byte length.)
    shape = (
        s != ""
        and all("0" <= c <= "9" for c in s[:-1])
        and ("0" <= s[-1] <= "9" or s[-1] == "X")
    )
    if not shape:
        return ErrorKind.CHARACTERS
    # Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if len(s) != 18:
        return ErrorKind.LENGTH
    # Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    # full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    # exactly; a date that does not exist is Date.
    if not _is_calendar_date(_field(s[6:10]), _field(s[10:12]), _field(s[12:14])):
        return ErrorKind.DATE
    # Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    # MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
    # The weighted sum modulo 11 selects the check character.
    index = _weighted_sum(_digits_of(s[:17]), weights) % 11
    # Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    # down to 2. The selected character must equal the 18th, else Checksum.
    return None if "10X98765432"[index] == s[17] else ErrorKind.CHECKSUM


def _compact_unchecked(value: str) -> str:
    # The number has no separators to strip, so the value is used exactly as given.
    return value
# TESTS
def test_covers_worked_cases() -> None:
    expect("01010519491231002X", ErrorKind.CHECKSUM)


def test_checks_check_x_and_leap_years() -> None:
    expect("11010519491231002X", None)
    expect("110105200002290021", None)
    expect("11010519000229002X", ErrorKind.DATE)
    expect("11010519491231002x", ErrorKind.CHARACTERS)
    expect("110105491231002", ErrorKind.LENGTH)

# ==== yisrael-teudat-zehut
def _validate_compact(s: str) -> ErrorKind | None:
    # The full nine-digit form, including leading zeros, is required.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    total = 0
    for i, n in enumerate(_digits_of(s)):
        # Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        product = n * (1 if i % 2 == 0 else 2)
        # A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product - 9 if product > 9 else product
    # The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return None if total % 10 == 0 else ErrorKind.CHECKSUM
# TESTS
def test_checks_nine_digits_and_luhn() -> None:
    expect("000000018", None)
    expect("18", ErrorKind.LENGTH)
    expect("000000019", ErrorKind.CHECKSUM)

# ==== iran-kod-e-melli
def _validate_compact(s: str) -> ErrorKind | None:
    # A national code is ten digits (the first three identify the issuing office).
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    # common placeholder input, so ten identical digits are rejected as Structure.
    if all(c == s[0] for c in s):
        return ErrorKind.STRUCTURE
    d = _digits_of(s)
    # The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    remainder = _weighted_sum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11
    # A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    check = remainder if remainder < 2 else 11 - remainder
    # The tenth digit must equal the computed check, else Checksum.
    return None if check == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_checks_repeated_digits_and_low_remainders() -> None:
    expect("0499370899", None)
    expect("0499370090", None)
    expect("0499370041", None)
    expect("1111111111", ErrorKind.STRUCTURE)
    expect("0499370890", ErrorKind.CHECKSUM)

# ==== al-imarat-raqm-al-huwiyah
def _validate_compact(s: str) -> ErrorKind | None:
    # An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    shape = _check_digits(s, 15)
    if shape is not None:
        return shape
    # 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    # it, so any other prefix is Structure.
    if not s.startswith("784"):
        return ErrorKind.STRUCTURE
    # The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("084198012345678", ErrorKind.STRUCTURE)
    expect("784098012345678", ErrorKind.CHECKSUM)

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

# ==== prathet-thai-lek-prajam-tua-prachachon
def _validate_compact(s: str) -> ErrorKind | None:
    # A Thai national ID number is thirteen digits (the first gives the person's category).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # The first twelve digits are weighted 13 down to 2 from the left.
    total = _weighted_sum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2])
    # The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    # It must equal the thirteenth digit, else Checksum.
    return None if (11 - total % 11) % 10 == d[12] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0101700203514", ErrorKind.CHECKSUM)

# ==== australia-individual-healthcare-identifier
def _validate_compact(s: str) -> ErrorKind | None:
    # An IHI is sixteen digits, in the same format as a card number.
    shape = _check_digits(s, 16)
    if shape is not None:
        return shape
    # 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    # individual (providers and organisations use 1 and 2); any other start is Structure.
    if not s.startswith("800360"):
        return ErrorKind.STRUCTURE
    # The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("800360876543210", ErrorKind.LENGTH)
    expect("0003608765432109", ErrorKind.STRUCTURE)
    expect("8003600765432109", ErrorKind.CHECKSUM)

# ==== united-states-social-security-number
def _validate_compact(s: str) -> ErrorKind | None:
    # An SSN is nine digits.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # Digits 1-3 are the area number.
    area = _field(s[:3])
    # The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    # (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    # Structure; there is no checksum, so nothing else can be verified.
    if area == 0 or area == 666 or area >= 900 or s[3:5] == "00" or s[5:] == "0000":
        return ErrorKind.STRUCTURE
    return None
# TESTS
def test_checks_excluded_area_group_and_serial() -> None:
    expect("123-45-6789", None)
    expect("000-45-6789", ErrorKind.STRUCTURE)
    expect("666-45-6789", ErrorKind.STRUCTURE)
    expect("900-45-6789", ErrorKind.STRUCTURE)
    expect("123-00-6789", ErrorKind.STRUCTURE)
    expect("123-45-0000", ErrorKind.STRUCTURE)

# ==== qazaqstan-zheke-saikestendiru-nomiri
def _validate_compact(s: str) -> ErrorKind | None:
    # An IIN is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if not 1 <= d[6] <= 6:
        return ErrorKind.STRUCTURE
    # Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    century = 1800 + (d[6] - 1) // 2 * 100
    # Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    # date, leap years included, can be checked; an impossible date is Date.
    if not _is_calendar_date(century + _field(s[0:2]), _field(s[2:4]), _field(s[4:6])):
        return ErrorKind.DATE
    # First pass: the first eleven digits weighted 1 to 11, modulo 11.
    check = _weighted_sum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11
    # A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    # (3 to 11, then 1, 2).
    if check == 10:
        check = _weighted_sum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11
    # If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    # the check. Either failure is Checksum.
    return None if check != 10 and check == d[11] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("050101300016", ErrorKind.CHECKSUM)

# ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
def _validate_compact(s: str) -> ErrorKind | None:
    # The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    # 31 December 1899 (the birth date), but that is not checked here.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # Python integers are signed, so the negative first weight needs no special type.
    d = _digits_of(s)
    # The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    total = _weighted_sum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7])
    # Python % with a positive divisor keeps the remainder in 0 to 10 even for a negative sum
    # (as Rust rem_euclid does); then modulo 10 turns 10 into 0. The result must equal the
    # tenth digit, else Checksum.
    return None if total % 11 % 10 == d[9] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("300632185", ErrorKind.LENGTH)
    expect("0006321856", ErrorKind.CHECKSUM)

# ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
def _validate_compact(s: str) -> ErrorKind | None:
    # Both the national ID and the iqama are ten digits.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    # leading digits are not issued, so they are Structure.
    if not s.startswith(("1", "2")):
        return ErrorKind.STRUCTURE
    # The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("0000000008", ErrorKind.STRUCTURE)
    expect("2000000008", ErrorKind.CHECKSUM)

# ==== malaysia-kad-pengenalan
def _validate_compact(s: str) -> ErrorKind | None:
    # A MyKad number is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    # February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    # digit odd for men) are not checked. An impossible date is Date.
    return None if _is_month_day(_field(s[2:4]), _field(s[4:6])) else ErrorKind.DATE
# TESTS
def test_checks_month_day_and_leap_day() -> None:
    expect("800101-14-5678", None)
    expect("990229-14-5678", None)
    expect("800230-14-5678", ErrorKind.DATE)

# ==== indonesia-nomor-induk-kependudukan
def _validate_compact(s: str) -> ErrorKind | None:
    # A NIK is sixteen digits.
    shape = _check_digits(s, 16)
    if shape is not None:
        return shape
    # Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    # No province is numbered 00, so that start is Structure.
    if s.startswith("00"):
        return ErrorKind.STRUCTURE
    # Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    day = _field(s[6:8])
    if day > 40:
        day -= 40
    # Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    # must be possible in some year, else Date.
    return None if _is_month_day(_field(s[8:10]), day) else ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("0071014501800001", ErrorKind.STRUCTURE)
