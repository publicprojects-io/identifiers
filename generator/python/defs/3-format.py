# ==== aotearoa-national-health-index
def _validate_compact(s: str) -> ErrorKind | None:
    # The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    # A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    letters = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    # Anything other than digits and upper-case letters is a Characters error.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Both formats are exactly seven characters long; anything else is a Length error.
    if len(s) != 7:
        return ErrorKind.LENGTH

    # True when the character is one of the 24 NHI letters (so I and O are rejected).
    def letter(c: str) -> bool:
        return c in letters

    # Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    # character class here, or an I or O, is a Structure error.
    if not (all(letter(c) for c in s[:3]) and _is_digits(s[3:5])):
        return ErrorKind.STRUCTURE
    # New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    # is unconfirmed, so the shape alone is accepted and no check is applied.
    if letter(s[5]) and letter(s[6]):
        return None
    # Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    # digit) are digits. A mix such as one letter and one digit fits neither format.
    if not _is_digits(s[5:7]):
        return ErrorKind.STRUCTURE

    # Value of one character: a letter is its 1-based position in the alphabet, a digit its
    # face value. Only letters and digits can reach here.
    def value(c: str) -> int:
        i = letters.find(c)
        return i + 1 if i >= 0 else ord(c) - 48

    # Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    values = [value(c) for c in s[:6]]
    remainder = _weighted_sum(values, [7, 6, 5, 4, 3, 2]) % 11
    # A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    # never issued, so this is reported as a Checksum error.
    if remainder == 0:
        return ErrorKind.CHECKSUM
    # The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    # must equal the last digit, else a Checksum error.
    return None if (11 - remainder) % 10 == ord(s[6]) - 48 else ErrorKind.CHECKSUM
# TESTS
def test_checks_the_original_format() -> None:
    # A valid original-format number whose check digit matches.
    expect("ZZZ0024", None)
    # Another valid number with ordinary letters, from the published test range.
    expect("ABC1235", None)
    # The same payload as a valid number with a wrong final digit fails the check.
    expect("ZZZ0017", ErrorKind.CHECKSUM)
    # The letter I is not in the NHI alphabet, so the shape is wrong.
    expect("ZZI0016", ErrorKind.STRUCTURE)
    # Lower-case letters are not accepted.
    expect("zzz0016", ErrorKind.CHARACTERS)


def test_accepts_the_new_format_shape() -> None:
    # AAANNAX: the new format is accepted on shape alone.
    expect("ABC12DV", None)
    # A letter then a digit at the end fits neither format.
    expect("ABC12D1", ErrorKind.STRUCTURE)
    # The letter O is excluded from the alphabet in the new format too.
    expect("ABC12OV", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("ZZZ001", ErrorKind.LENGTH)

# ==== brasil-cartao-nacional-de-saude
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters) and exactly fifteen of them (else Length).
    shape = _check_digits(s, 15)
    if shape is not None:
        return shape
    # The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    # provisional one. Any other leading digit is not issued, so it is a Structure error.
    if s[0] not in "12789":
        return ErrorKind.STRUCTURE
    # Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    weights = list(range(15, 0, -1))
    # A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    return None if _weighted_sum(_digits_of(s), weights) % 11 == 0 else ErrorKind.CHECKSUM
# TESTS
def test_checks_the_weighted_sum() -> None:
    # Changing the last digit of a valid number breaks the multiple-of-11 sum.
    expect("700000000000006", ErrorKind.CHECKSUM)
    # A leading 3 is not a card type that is issued.
    expect("300000000000005", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("70000000000000", ErrorKind.LENGTH)

# ==== cesko-cestovni-pas
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    # applied because none is published.
    return _check_digits(s, 8, 9)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567", ErrorKind.LENGTH)

# ==== kypros-national-passport-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear; anything else is a Characters error.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    # (biometric) is 9. Any other first character is not a known series: Structure.
    if s[0] == "E":
        ok = len(s) == 7
    elif s[0] == "K":
        ok = len(s) == 9
    else:
        return ErrorKind.STRUCTURE
    # A known series letter with the other series' length (or any other length) is Length.
    if not ok:
        return ErrorKind.LENGTH
    # Everything after the series letter must be digits. No check digit is applied because
    # none is published.
    return None if _is_digits(s[1:]) else ErrorKind.STRUCTURE
# TESTS
def test_accepts_both_generations() -> None:
    # An older E-series passport number of seven characters.
    expect("E123456", None)
    # An E-series number with the K-series length is rejected on length.
    expect("E12345678", ErrorKind.LENGTH)
    # X is not a passport series letter.
    expect("X1234567", ErrorKind.STRUCTURE)

# ==== ellada-dematerialised-securities-system
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: ten digits. No check digit is applied because none is published.
    return _check_digits(s, 10)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456789", ErrorKind.LENGTH)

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

# ==== eire-individual-health-identifier
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: ten digits. No check digit is applied because the HSE publishes none.
    return _check_digits(s, 10)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456789", ErrorKind.LENGTH)

# ==== liechtenstein-national-identity-card-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    # The error reported is the one from the 2+9 attempt. No check digit is published.
    if _letters_then_digits(s, 2, 8) is None:
        return None
    return _letters_then_digits(s, 2, 9)


def _letters_then_digits(s: str, letters: int, digits: int) -> ErrorKind | None:
    """Checks that ``s`` is exactly ``letters`` upper-case letters followed by ``digits``
    digits: a non-alphanumeric or lower-case character is ``CHARACTERS``, the wrong total length
    is ``LENGTH``, and letters and digits in the wrong places are ``STRUCTURE``."""
    # Reject anything outside digits and upper-case letters first.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The total length is fixed by the layout.
    if len(s) != letters + digits:
        return ErrorKind.LENGTH
    # The prefix must be all letters and the rest all digits.
    if _is_upper(s[:letters]) and _is_digits(s[letters:]):
        return None
    return ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("ID0221435860", ErrorKind.LENGTH)
    expect("0D022143586", ErrorKind.STRUCTURE)

# ==== liechtenstein-passport-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: one letter then five digits. No check digit is applied because none is
    # published.
    return _letters_then_digits(s, 1, 5)


def _letters_then_digits(s: str, letters: int, digits: int) -> ErrorKind | None:
    """Checks that ``s`` is exactly ``letters`` upper-case letters followed by ``digits``
    digits: a non-alphanumeric or lower-case character is ``CHARACTERS``, the wrong total length
    is ``LENGTH``, and letters and digits in the wrong places are ``STRUCTURE``."""
    # Reject anything outside digits and upper-case letters first.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The total length is fixed by the layout.
    if len(s) != letters + digits:
        return ErrorKind.LENGTH
    # The prefix must be all letters and the rest all digits.
    if _is_upper(s[:letters]) and _is_digits(s[letters:]):
        return None
    return ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("R0053", ErrorKind.LENGTH)
    expect("000536", ErrorKind.STRUCTURE)

# ==== portugal-passaporte
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: one letter then six digits. No check digit is applied because none is
    # published.
    return _letters_then_digits(s, 1, 6)


def _letters_then_digits(s: str, letters: int, digits: int) -> ErrorKind | None:
    """Checks that ``s`` is exactly ``letters`` upper-case letters followed by ``digits``
    digits: a non-alphanumeric or lower-case character is ``CHARACTERS``, the wrong total length
    is ``LENGTH``, and letters and digits in the wrong places are ``STRUCTURE``."""
    # Reject anything outside digits and upper-case letters first.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The total length is fixed by the layout.
    if len(s) != letters + digits:
        return ErrorKind.LENGTH
    # The prefix must be all letters and the rest all digits.
    if _is_upper(s[:letters]) and _is_digits(s[letters:]):
        return None
    return ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("C12345", ErrorKind.LENGTH)
    expect("0123456", ErrorKind.STRUCTURE)

# ==== romania-pasaport
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: two letters then six digits. No check digit is applied because none is
    # published.
    return _letters_then_digits(s, 2, 6)


def _letters_then_digits(s: str, letters: int, digits: int) -> ErrorKind | None:
    """Checks that ``s`` is exactly ``letters`` upper-case letters followed by ``digits``
    digits: a non-alphanumeric or lower-case character is ``CHARACTERS``, the wrong total length
    is ``LENGTH``, and letters and digits in the wrong places are ``STRUCTURE``."""
    # Reject anything outside digits and upper-case letters first.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The total length is fixed by the layout.
    if len(s) != letters + digits:
        return ErrorKind.LENGTH
    # The prefix must be all letters and the rest all digits.
    if _is_upper(s[:letters]) and _is_digits(s[letters:]):
        return None
    return ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("AB12345", ErrorKind.LENGTH)
    expect("0B123456", ErrorKind.STRUCTURE)

# ==== slovensko-pas
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: two letters then seven digits. No check digit is applied because none is
    # published.
    return _letters_then_digits(s, 2, 7)


def _letters_then_digits(s: str, letters: int, digits: int) -> ErrorKind | None:
    """Checks that ``s`` is exactly ``letters`` upper-case letters followed by ``digits``
    digits: a non-alphanumeric or lower-case character is ``CHARACTERS``, the wrong total length
    is ``LENGTH``, and letters and digits in the wrong places are ``STRUCTURE``."""
    # Reject anything outside digits and upper-case letters first.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The total length is fixed by the layout.
    if len(s) != letters + digits:
        return ErrorKind.LENGTH
    # The prefix must be all letters and the rest all digits.
    if _is_upper(s[:letters]) and _is_digits(s[letters:]):
        return None
    return ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("AB123456", ErrorKind.LENGTH)
    expect("0B1234567", ErrorKind.STRUCTURE)

# ==== lietuva-pasas
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eight digits. No check digit is applied because none is published.
    return _check_digits(s, 8)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567", ErrorKind.LENGTH)

# ==== malta-national-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear; anything else is a Characters error.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Seven digits plus one suffix letter make eight characters.
    if len(s) != 8:
        return ErrorKind.LENGTH
    # Positions 0-6 must be digits and position 7 one of the eight registration suffix
    # letters; any other letter there is a Structure error. No check digit is applied because
    # none is published.
    return None if _is_digits(s[:7]) and s[7] in "ABGHLMPZ" else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("0123456", ErrorKind.LENGTH)
    expect("A123456M", ErrorKind.STRUCTURE)

# ==== malta-passport-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: seven digits. No check digit is applied because none is published.
    return _check_digits(s, 7)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456", ErrorKind.LENGTH)

# ==== nederland-paspoort-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Dutch passports and identity cards share one document-number layout.
    return _dutch_document_number(s)


def _dutch_document_number(s: str) -> ErrorKind | None:
    """Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
    ``CHARACTERS`` or ``LENGTH``), two letters first, a digit last, and no letter O anywhere
    (else ``STRUCTURE``). No check digit is published, so none is applied."""
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The document number is always nine characters.
    if len(s) != 9:
        return ErrorKind.LENGTH
    # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    # letter O is never issued so it cannot be confused with the digit 0.
    shape = _is_upper(s[:2]) and "0" <= s[8] <= "9" and "O" not in s
    # Any deviation from that layout is a Structure error.
    return None if shape else ErrorKind.STRUCTURE
# TESTS
def test_rejects_the_letter_o() -> None:
    # The letter O is never used in a document number.
    expect("SPOCI2014", ErrorKind.STRUCTURE)
    # The second character must be a letter, not a digit.
    expect("S1ECI2014", ErrorKind.STRUCTURE)
    # The last character must be a digit.
    expect("SPECI201X", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("SPECI201", ErrorKind.LENGTH)

# ==== nederland-identiteitskaart-nummer
def _validate_compact(s: str) -> ErrorKind | None:
    # Identity cards use the same document-number layout as Dutch passports.
    return _dutch_document_number(s)


def _dutch_document_number(s: str) -> ErrorKind | None:
    """Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
    ``CHARACTERS`` or ``LENGTH``), two letters first, a digit last, and no letter O anywhere
    (else ``STRUCTURE``). No check digit is published, so none is applied."""
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # The document number is always nine characters.
    if len(s) != 9:
        return ErrorKind.LENGTH
    # Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    # letter O is never issued so it cannot be confused with the digit 0.
    shape = _is_upper(s[:2]) and "0" <= s[8] <= "9" and "O" not in s
    # Any deviation from that layout is a Structure error.
    return None if shape else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("IZR12345", ErrorKind.LENGTH)
    expect("0ZR123456", ErrorKind.STRUCTURE)

# ==== pilipinas-philhealth-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return _check_digits(s, 12)
# TESTS
def test_covers_worked_cases() -> None:
    expect("12345678901", ErrorKind.LENGTH)

# ==== hanguk-jumin-deungnok-beonho
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters), thirteen of them (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    # 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    if s[6] in "90":
        century = 1800
    elif s[6] in "1256":
        century = 1900
    else:
        century = 2000
    # Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    # must exist, else a Date error. The legacy check digit is not applied because numbers
    # issued since October 2020 no longer satisfy it.
    if _is_calendar_date(century + _field(s[0:2]), _field(s[2:4]), _field(s[4:6])):
        return None
    return ErrorKind.DATE
# TESTS
def test_uses_the_century_digit() -> None:
    # Century digit 3 means 2000, a leap year, so 29 February exists.
    expect("000229-3000000", None)
    # Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    expect("000229-1000000", ErrorKind.DATE)


def test_covers_worked_cases() -> None:
    expect("800101123456", ErrorKind.LENGTH)

# ==== misr-al-raqm-al-qawmi
def _validate_compact(s: str) -> ErrorKind | None:
    # Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    # Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    # governorates, and 88 for people born abroad.
    governorates = (
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31,
        32, 33, 34, 35, 88
    )
    # Digits only (else Characters), fourteen of them (else Length).
    shape = _check_digits(s, 14)
    if shape is not None:
        return shape
    # Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    # not issued, so they are a Structure error.
    if s[0] == "2":
        century = 1900
    elif s[0] == "3":
        century = 2000
    else:
        return ErrorKind.STRUCTURE
    # Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if not _is_calendar_date(century + _field(s[1:3]), _field(s[3:5]), _field(s[5:7])):
        return ErrorKind.DATE
    # Positions 7-8 are the governorate of birth, which must be in the table. The serial
    # (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    return None if _field(s[7:9]) in governorates else ErrorKind.STRUCTURE
# TESTS
def test_checks_century_date_and_governorate() -> None:
    # Century digit 1 is not issued.
    expect("19001011234567", ErrorKind.STRUCTURE)
    # 30 February 1990 is not a real date.
    expect("29002301234567", ErrorKind.DATE)
    # Governorate 99 does not exist.
    expect("29001019934567", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("2900101123456", ErrorKind.LENGTH)

# ==== viet-nam-can-cuoc-cong-dan
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: twelve digits. No check digit is applied because none is published.
    return _check_digits(s, 12)
# TESTS
def test_covers_worked_cases() -> None:
    expect("00108012345", ErrorKind.LENGTH)

# ==== pakistan-computerized-national-identity-card
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters), thirteen of them (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    # they are a Structure error. There is no check digit to apply.
    return None if "1" <= s[0] <= "7" else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("352021234567", ErrorKind.LENGTH)
    expect("0520212345671", ErrorKind.STRUCTURE)

# ==== colombia-cedula-de-ciudadania
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return _check_digits(s, 6, 7, 8, 9, 10)
# TESTS
def test_covers_worked_cases() -> None:
    expect("10203040500", ErrorKind.LENGTH)

# ==== nigeria-national-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eleven digits. No check digit is applied because none is published.
    return _check_digits(s, 11)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567890", ErrorKind.LENGTH)

# ==== peru-documento-nacional-de-identidad
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (the check character can be a letter).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Eight digits alone, or eight digits plus the check character.
    if len(s) != 8 and len(s) != 9:
        return ErrorKind.LENGTH
    # The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    # Characters because the number part allows only digits.
    if not _is_digits(s[:8]):
        return ErrorKind.CHARACTERS
    # Without the optional check character there is nothing more to verify.
    if len(s) == 8:
        return None
    # r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    # the two equivalent check tables below.
    r = _weighted_sum(_digits_of(s[:8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11
    check = s[8]
    # The check may be printed as a digit (table 65432110987) or as a letter (table
    # KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    if "65432110987"[r] == check or "KJIHGFEDCBA"[r] == check:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_accepts_with_or_without_the_check_character() -> None:
    # The bare eight-digit number has no check to fail.
    expect("10117410", None)
    # The letter form of the check character is accepted (G pairs with digit 2).
    expect("10117410-G", None)
    # A wrong check digit is rejected.
    expect("10117410-3", ErrorKind.CHECKSUM)


def test_covers_worked_cases() -> None:
    expect("1011741020", ErrorKind.LENGTH)

# ==== republica-dominicana-cedula-de-identidad-y-electoral
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eleven digits. The Luhn check is not enforced here because some valid early
    # cédulas fail it; luhn_check_passes exposes it as an advisory check instead.
    return _check_digits(s, 11)


def luhn_check_passes(value: str) -> bool:
    """True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
    not a rejection: a few early numbers fail it and are still valid."""
    # Strip the dashes, then run the standard Luhn check over all eleven digits.
    return _luhn_valid(compact(value))
# TESTS
def test_luhn_is_advisory() -> None:
    # A number failing Luhn is still accepted by validate.
    expect("001-1391820-4", None)
    # The advisory check reports the Luhn failure.
    assert not luhn_check_passes("001-1391820-4")
    # The documented example passes, while empty or non-digit strings fail.
    assert luhn_check_passes("001-1391820-5")
    assert not luhn_check_passes("")
    assert not luhn_check_passes("001-1391820-A")


def test_covers_worked_cases() -> None:
    expect("0011391820", ErrorKind.LENGTH)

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

# ==== guatemala-codigo-unico-de-identificacion
def _validate_compact(s: str) -> ErrorKind | None:
    # Number of municipalities in each of the 22 departments, indexed by department code
    # minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    municipalities = (
        17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17
    )
    # Digits only (else Characters), thirteen of them (else Length).
    shape = _check_digits(s, 13)
    if shape is not None:
        return shape
    # Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    # (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    department = _field(s[9:11])
    municipality = _field(s[11:13])
    # Look up the municipality count for the department; department 00 and codes above 22
    # fall off the table, both reported as Structure.
    if not 1 <= department <= len(municipalities):
        return ErrorKind.STRUCTURE
    count = municipalities[department - 1]
    # The municipality must be 01 up to that department's count, else Structure.
    return None if 1 <= municipality <= count else ErrorKind.STRUCTURE
# TESTS
def test_checks_department_and_municipality() -> None:
    # Department 23 does not exist.
    expect("2643138602301", ErrorKind.STRUCTURE)
    # Department 01 has only 17 municipalities, so 18 is out of range.
    expect("2643138600118", ErrorKind.STRUCTURE)
    # Municipality 17, the last one in department 01, is accepted.
    expect("2643138600117", None)


def test_covers_worked_cases() -> None:
    expect("264313860010", ErrorKind.LENGTH)

# ==== mauritius-national-identity-card-number
def _validate_compact(s: str) -> ErrorKind | None:
    # The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    # Only the first 17 entries (0-9, A-G) can appear as a check character.
    alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Letter + DDMMYY + six-digit serial + check character = 14.
    if len(s) != 14:
        return ErrorKind.LENGTH
    # Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    # digits. Anything else is a Structure error.
    if not "A" <= s[0] <= "Z" or not _is_digits(s[1:13]):
        return ErrorKind.STRUCTURE
    # Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    # month-day pair is checked (29 February always allowed); else a Date error.
    if not _is_month_day(_field(s[3:5]), _field(s[1:3])):
        return ErrorKind.DATE
    # Value of a character: its index in the alphabet (always found, since s is upper alnum).
    # Weighted sum of positions 0-12 with weights 14 down to 2.
    total = sum(alphabet.index(c) * w for c, w in zip(s[:13], range(14, 1, -1), strict=False))
    # The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    index = (17 - total % 17) % 17
    # The last character (position 13) must be the alphabet entry at index, else a Checksum
    # error.
    return None if alphabet[index] == s[13] else ErrorKind.CHECKSUM
# TESTS
def test_checks_date_and_check_character() -> None:
    # A wrong check character is rejected.
    expect("J0101801234566", ErrorKind.CHECKSUM)
    # Day 32 is not a real day of the month.
    expect("J3201801234565", ErrorKind.DATE)


def test_covers_worked_cases() -> None:
    expect("J010180123456", ErrorKind.LENGTH)
    expect("00101801234565", ErrorKind.STRUCTURE)

# ==== ghana-card-personal-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear once the hyphens are removed.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if not 12 <= len(s) <= 14:
        return ErrorKind.LENGTH
    # Positions 0-2 are the country prefix (letters) and everything up to the last character
    # is digits. The final character is left unchecked because its algorithm is unpublished.
    return None if _is_upper(s[:3]) and _is_digits(s[3:-1]) else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("00000000000000000000", ErrorKind.LENGTH)
    expect("0HA1234567891", ErrorKind.STRUCTURE)

# ==== ityopya-fayda-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: twelve digits. No check digit is applied because none is published.
    return _check_digits(s, 12)
# TESTS
def test_covers_worked_cases() -> None:
    expect("12345678901", ErrorKind.LENGTH)

# ==== bangladesh-national-identity-card
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    # because none is published.
    return _check_digits(s, 10, 13, 17)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456789", ErrorKind.LENGTH)

# ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
def _validate_compact(s: str) -> ErrorKind | None:
    # Digits only (else Characters), fourteen of them (else Length).
    shape = _check_digits(s, 14)
    if shape is not None:
        return shape
    # Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    # other values are a Structure error. No check digit is applied because none is published.
    return None if "1" <= s[0] <= "6" else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("3123456789012", ErrorKind.LENGTH)
    expect("01234567890123", ErrorKind.STRUCTURE)

# ==== sri-lanka-national-identity-card
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear (the old form ends in V or X).
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Pick out the three-digit day-of-year field according to the form:
    # old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    # new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    # any other length is Length.
    if len(s) == 10 and _is_digits(s[:9]) and s[9] in "VX":
        day = _field(s[2:5])
    elif len(s) == 12 and _is_digits(s):
        day = _field(s[4:7])
    elif len(s) in (10, 12):
        return ErrorKind.STRUCTURE
    else:
        return ErrorKind.LENGTH
    # The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    # error. No check digit is applied because none is published.
    return None if 1 <= day <= 366 or 501 <= day <= 866 else ErrorKind.DATE
# TESTS
def test_accepts_both_forms() -> None:
    # The twelve-digit form issued since 2016.
    expect("197419202757", None)
    # Day 399 falls between the male and female ranges.
    expect("743992757V", ErrorKind.DATE)
    # The old form must end in V or X.
    expect("742192757Q", ErrorKind.STRUCTURE)


def test_covers_worked_cases() -> None:
    expect("742192757", ErrorKind.LENGTH)
