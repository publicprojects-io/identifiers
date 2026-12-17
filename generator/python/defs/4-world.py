# ==== al-jazair-al-raqm-al-tarifi-al-watani
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eighteen digits. The control key is not checked because its algorithm is
    # not published.
    return _check_digits(s, 18)
# TESTS
def test_covers_worked_cases() -> None:
    expect("10900160123456001", ErrorKind.LENGTH)

# ==== al-kuwayt-al-raqm-al-madani
def _validate_compact(s: str) -> ErrorKind | None:
    # A Civil ID number is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    # is a Structure error.
    if not 2 <= d[0] <= 3:
        return ErrorKind.STRUCTURE
    # Map 2 to 1900 and 3 to 2000.
    century = 1700 + d[0] * 100
    # Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if not _is_calendar_date(century + _field(s[1:3]), _field(s[3:5]), _field(s[5:7])):
        return ErrorKind.DATE
    # The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    check = 11 - _weighted_sum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11
    # A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    # digit must equal it. Either failure is Checksum.
    return None if check < 10 and check == d[11] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("29001150123", ErrorKind.LENGTH)
    expect("190011501239", ErrorKind.STRUCTURE)
    expect("290013501239", ErrorKind.DATE)
    expect("290011501238", ErrorKind.CHECKSUM)
    expect("290011501247", None)
    expect("000000000027", ErrorKind.STRUCTURE)

# ==== al-urdun-al-raqm-al-watani
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: ten digits. No check digit is applied because none is published.
    return _check_digits(s, 10)
# TESTS
def test_covers_worked_cases() -> None:
    expect("957101234", ErrorKind.LENGTH)

# ==== angola-bilhete-de-identidade
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear once separators are removed.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Nine digits, two characters and three digits make fourteen.
    if len(s) != 14:
        return ErrorKind.LENGTH
    # Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    # calls them alphanumeric). A letter elsewhere is a Structure error.
    return None if _is_digits(s[:9]) and _is_digits(s[11:]) else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("000000000LA00", ErrorKind.LENGTH)
    expect("00000000ALA000", ErrorKind.STRUCTURE)
    expect("000000000LA00A", ErrorKind.STRUCTURE)
    expect("12345678901000", None)

# ==== azerbaycan-ferdi-identifikasiya-nomresi
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # A FIN is exactly seven characters.
    if len(s) != 7:
        return ErrorKind.LENGTH
    # The letter O is never issued, to avoid confusion with the digit 0: Structure.
    return ErrorKind.STRUCTURE if "O" in s else None
# TESTS
def test_covers_worked_cases() -> None:
    expect("5VBK5V", ErrorKind.LENGTH)
    expect("5VBK5VO", ErrorKind.STRUCTURE)
    expect("5VBK5V0", None)

# ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
def _validate_compact(s: str) -> ErrorKind | None:
    # A VOEN is ten digits.
    shape = _check_digits(s, 10)
    if shape is not None:
        return shape
    # The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    # The ninth digit is not checked because its algorithm is not published.
    return None if s[9] in ("1", "2") else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("140005742", ErrorKind.LENGTH)
    expect("1400057423", ErrorKind.STRUCTURE)
    expect("1525855852", None)

# ==== bharat-ayushman-bharat-health-account-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: fourteen digits. No check digit is applied because none is published.
    return _check_digits(s, 14)
# TESTS
def test_covers_worked_cases() -> None:
    expect("1234567890123", ErrorKind.LENGTH)

# ==== bharat-permanent-account-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # A PAN is exactly ten characters.
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if not (_is_upper(s[:5]) and _is_digits(s[5:9]) and _is_upper(s[9:])):
        return ErrorKind.STRUCTURE
    # Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    # Either failure is Structure. The check letter is not checked.
    return None if s[3] in "ABCFGHJLPT" and _field(s[5:9]) != 0 else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("ABCPE1234", ErrorKind.LENGTH)
    expect("ABCPE12345", ErrorKind.STRUCTURE)
    expect("ABCXE1234F", ErrorKind.STRUCTURE)
    expect("ABCPE0000F", ErrorKind.STRUCTURE)
    expect("ABCCE1234F", None)

# ==== kenya-kra-personal-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # A KRA PIN is exactly eleven characters.
    if len(s) != 11:
        return ErrorKind.LENGTH
    # Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    # letter; anything else is Structure.
    if s[0] in ("A", "P") and _is_digits(s[1:10]) and "A" <= s[10] <= "Z":
        return None
    return ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("A12345678Z", ErrorKind.LENGTH)
    expect("B123456789Z", ErrorKind.STRUCTURE)
    expect("A1234567890", ErrorKind.STRUCTURE)
    expect("P051234567Q", None)

# ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
def _validate_compact(s: str) -> ErrorKind | None:
    # A personal identification number (PIN) is fourteen digits.
    shape = _check_digits(s, 14)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    # Structure.
    if s[0] not in ("1", "2"):
        return ErrorKind.STRUCTURE
    # Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    # digit is not checked because its algorithm is not published.
    if _is_calendar_date(_field(s[5:9]), _field(s[3:5]), _field(s[1:3])):
        return None
    return ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("2150119901001", ErrorKind.LENGTH)
    expect("01501199010012", ErrorKind.STRUCTURE)
    expect("23002199010012", ErrorKind.DATE)
    expect("12902200050011", None)

# ==== libya-al-raqm-al-watani
def _validate_compact(s: str) -> ErrorKind | None:
    # A national number is twelve digits.
    shape = _check_digits(s, 12)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if s[0] not in ("1", "2"):
        return ErrorKind.STRUCTURE
    # Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    # check digit is not checked because its algorithm is not published.
    return None if 1900 <= _field(s[1:5]) <= 2099 else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("11980001234", ErrorKind.LENGTH)
    expect("319800012345", ErrorKind.STRUCTURE)
    expect("118800012345", ErrorKind.STRUCTURE)
    expect("220050012345", None)

# ==== mocambique-numero-unico-de-identificacao-tributaria
def _validate_compact(s: str) -> ErrorKind | None:
    # A NUIT is nine digits.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    d = _digits_of(s)
    # The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    remainder = _weighted_sum(d, [8, 9, 4, 5, 6, 7, 8, 9]) % 11
    # A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    # digit must equal it, else Checksum.
    check = 1 if remainder == 10 else remainder
    return None if check == d[8] else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("12345678", ErrorKind.LENGTH)
    expect("123456784", ErrorKind.CHECKSUM)
    expect("401626638", None)
    expect("100000131", None)
    expect("100000130", ErrorKind.CHECKSUM)

# ==== mongol-registriin-dugaar
def _validate_compact(s: str) -> ErrorKind | None:
    # The Mongolian Cyrillic upper-case alphabet: the Russian letters plus O-bar and straight
    # U (written as escapes to keep the code ASCII).
    letters = (
        "\u0410\u0411\u0412\u0413\u0414\u0415\u0401\u0416\u0417\u0418\u0419\u041a"
        "\u041b\u041c\u041d\u041e\u04e8\u041f\u0420\u0421\u0422\u0423\u04ae\u0424"
        "\u0425\u0426\u0427\u0428\u0429\u042a\u042b\u042c\u042d\u042e\u042f"
    )

    # True when the character (one code point) is one of the 35 letters.
    def letter(c: str) -> bool:
        return c in letters

    # True when the character is an ASCII digit.
    def digit(c: str) -> bool:
        return "0" <= c <= "9"

    # A Python str is a sequence of code points, the twin of the Rust character list.
    # Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    # fails too); anything else is Characters.
    if s == "" or not all(digit(c) or letter(c) for c in s):
        return ErrorKind.CHARACTERS
    # Two letters and eight digits: ten characters (not bytes), else Length.
    if len(s) != 10:
        return ErrorKind.LENGTH
    # Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if not (letter(s[0]) and letter(s[1]) and all(digit(c) for c in s[2:])):
        return ErrorKind.STRUCTURE
    # The eight digits, now ASCII.
    d = s[2:]
    # A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    month = _field(d[2:4])
    if month > 20:
        year, month = 2000 + _field(d[:2]), month - 20
    else:
        year = 1900 + _field(d[:2])
    # The birth date must be a real day, else Date. The control digit is not checked.
    return None if _is_calendar_date(year, month, _field(d[4:6])) else ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("\u0423\u04119001011", ErrorKind.LENGTH)
    expect("\u0423190010112", ErrorKind.STRUCTURE)
    expect("\u0423\u041190130112", ErrorKind.DATE)
    expect("\u04e8\u04ae02270934", None)
    expect("\u0443\u043190010112", ErrorKind.CHARACTERS)
    expect("UB90010112", ErrorKind.CHARACTERS)

# ==== pilipinas-philsys-card-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: sixteen digits. No check digit is applied because none is published.
    return _check_digits(s, 16)
# TESTS
def test_covers_worked_cases() -> None:
    expect("123456789012", ErrorKind.LENGTH)

# ==== qatar-al-raqm-al-shakhsi
def _validate_compact(s: str) -> ErrorKind | None:
    # A QID is eleven digits.
    shape = _check_digits(s, 11)
    if shape is not None:
        return shape
    # The first digit is the century of birth: 2 or 3; anything else is Structure.
    return None if s[0] in ("2", "3") else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("2856341234", ErrorKind.LENGTH)
    expect("18563412345", ErrorKind.STRUCTURE)

# ==== sakartvelo-piradi-nomeri
def _validate_compact(s: str) -> ErrorKind | None:
    # Format only: eleven digits. The check digit (position 2) is not checked because its
    # formula is not published.
    return _check_digits(s, 11)
# TESTS
def test_covers_worked_cases() -> None:
    expect("0100101234", ErrorKind.LENGTH)

# ==== senegal-carte-d-identite-biometrique-cedeao
def _validate_compact(s: str) -> ErrorKind | None:
    # A card number is seventeen digits.
    shape = _check_digits(s, 17)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if s[0] not in ("1", "2"):
        return ErrorKind.STRUCTURE
    # Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    if _is_calendar_date(_field(s[3:7]), _field(s[7:9]), _field(s[9:11])):
        return None
    return ErrorKind.DATE
# TESTS
def test_covers_worked_cases() -> None:
    expect("1011980011512345", ErrorKind.LENGTH)
    expect("30119800115123456", ErrorKind.STRUCTURE)
    expect("10119800230123456", ErrorKind.DATE)
    expect("21420000229000011", None)

# ==== senegal-numero-d-identification-national
def _validate_compact(s: str) -> ErrorKind | None:
    # Thirteen digits, or fourteen with the differentiation index.
    shape = _check_digits(s, 13, 14)
    if shape is not None:
        return shape
    # The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return None if s[0] in ("1", "2") else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("123419850123", ErrorKind.LENGTH)
    expect("3234198501234", ErrorKind.STRUCTURE)
    expect("22341985012341", None)

# ==== uganda-national-identification-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Only digits and upper-case letters may appear.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # A NIN is exactly fourteen characters.
    if len(s) != 14:
        return ErrorKind.LENGTH
    # Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    # is Structure.
    return None if _is_upper(s[:2]) and _is_digits(s[2:10]) else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("CM90123456ABC", ErrorKind.LENGTH)
    expect("C190123456ABCD", ErrorKind.STRUCTURE)
    expect("CM9012345AABCD", ErrorKind.STRUCTURE)
    expect("CF85012345678X", None)

# ==== zambia-national-registration-card-number
def _validate_compact(s: str) -> ErrorKind | None:
    # A National Registration Card number is nine digits once the slashes are removed.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # The last digit is the citizenship category, 1 to 3; anything else is Structure.
    return None if "1" <= s[8] <= "3" else ErrorKind.STRUCTURE
# TESTS
def test_covers_worked_cases() -> None:
    expect("12345678", ErrorKind.LENGTH)
    expect("123456/78/4", ErrorKind.STRUCTURE)
    expect("479974/11/3", None)

# ==== zimbabwe-national-registration-number
def _validate_compact(s: str) -> ErrorKind | None:
    # The check letters in order of remainder, 0 to 22.
    letters = "ZABCDEFGHJKLMNPQRSTVWXY"
    # Only digits and upper-case letters may appear once separators are removed.
    if not _is_upper_alnum(s):
        return ErrorKind.CHARACTERS
    # Two office digits, six or seven serial digits, one letter and two district digits.
    if not 11 <= len(s) <= 12:
        return ErrorKind.LENGTH
    n = len(s)
    letter = s[n - 3]
    # Everything but the third-last character is digits and that character is a letter, else
    # Structure.
    if not (_is_digits(s[: n - 3]) and "A" <= letter <= "Z" and _is_digits(s[n - 2 :])):
        return ErrorKind.STRUCTURE
    # The office code and serial as one number, modulo 23, indexes the letter table; a
    # different letter is Checksum.
    index = _modulo(s[: n - 3], 23)
    return None if letters[index] == letter else ErrorKind.CHECKSUM
# TESTS
def test_covers_worked_cases() -> None:
    expect("63123456B7", ErrorKind.LENGTH)
    expect("63123456778", ErrorKind.STRUCTURE)
    expect("63-123456C78", ErrorKind.CHECKSUM)
    expect("70-128273H70", None)
    expect("70-1282730L70", None)
    expect("08-123456S08", None)
