// ==== canada-social-insurance-number
private static E? ValidateCompact(string s)
{
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks luhn digit.</summary>
[Fact]
public void ChecksLuhnDigit()
{
    Assert.Null(Id.Validate("046 454 286"));
    Assert.Equal(E.Checksum, Id.Validate("046 454 287"));
}

// ==== australia-tax-file-number
private static E? ValidateCompact(string s)
{
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    return WeightedSum(DigitsOf(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks nine digit weights.</summary>
[Fact]
public void ChecksNineDigitWeights()
{
    Assert.Null(Id.Validate("123 456 782"));
    Assert.Equal(E.Length, Id.Validate("123 456 78"));
    Assert.Equal(E.Checksum, Id.Validate("123 456 783"));
}

// ==== bharat-aadhaar
private static E? ValidateCompact(string s)
{
    // An Aadhaar number is always twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.StartsWith('0') || s.StartsWith('1'))
    {
        return E.Structure;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return VerhoeffValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Rejects a leading one and a wrong check.</summary>
[Fact]
public void RejectsALeadingOneAndAWrongCheck()
{
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    Assert.Equal(E.Structure, Id.Validate("1341 2341 2346"));
    // The example number with its last digit changed fails the Verhoeff check.
    Assert.Equal(E.Checksum, Id.Validate("2341 2341 2345"));
}

// ==== chile-rol-unico-nacional
private static E? ValidateCompact(string s)
{
    // Character set: every character but the last is a digit (the RUT body), and the last is
    // the check character, a digit or the letter K standing for the value 10.
    var shape = s.Length > 0
        && (s.Length == 1 || IsDigits(s[..^1]))
        && (s[^1] is (>= '0' and <= '9') or 'K');
    // Any other character (a lower-case k included) is reported as Characters.
    if (!shape)
    {
        return E.Characters;
    }
    // The body has one to eight digits, so with the check character the length is 2 to 9.
    if (s.Length < 2 || s.Length > 9)
    {
        return E.Length;
    }
    // Modulo 11 checksum: walk the body from its rightmost digit leftwards with the weights
    // 2 3 4 5 6 7, starting again at 2 after 7 (i % 6 cycles through the six weights).
    var body = DigitsOf(s[..^1]);
    var sum = 0;
    for (var i = 0; i < body.Length; i++)
    {
        sum += body[body.Length - 1 - i] * (2 + (i % 6));
    }
    // The check value is 11 minus the remainder. Two values do not fit in one digit: 11 (a
    // remainder of 0) is written 0, and 10 is written K; 1 to 9 are written as that digit.
    var n = 11 - (sum % 11);
    var expected = n switch
    {
        11 => '0',
        10 => 'K',
        _ => (char)('0' + n),
    };
    // The computed character must equal the last character as given, else Checksum.
    return expected == s[^1] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks short body and k or zero check.</summary>
[Fact]
public void ChecksShortBodyAndKOrZeroCheck()
{
    Assert.Null(Id.Validate("1-9"));
    Assert.Null(Id.Validate("100008-K"));
    Assert.Null(Id.Validate("100002-0"));
    Assert.Equal(E.Characters, Id.Validate("100008-k"));
    Assert.Equal(E.Checksum, Id.Validate("12.345.678-0"));
}

// ==== uruguay-cedula-de-identidad
private static E? ValidateCompact(string s)
{
    // Older cédulas have six body digits and newer ones seven; with the check digit that is
    // seven or eight digits in all.
    if (CheckDigits(s, 7, 8) is { } shape)
    {
        return shape;
    }
    // The body is everything but the last (check) digit.
    // A six-digit body is left-padded with a zero so that it lines up with the seven weights.
    var body = DigitsOf(s[..^1].PadLeft(7, '0'));
    // The check digit is 10 minus the weighted sum (weights 2 9 8 7 6 3 4) modulo 10; the outer
    // % 10 turns a result of 10 into 0.
    var check = (10 - (WeightedSum(body, [2, 9, 8, 7, 6, 3, 4]) % 10)) % 10;
    // Compare with the last digit as given; a mismatch is Checksum.
    return check == Number(s[^1..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks six and seven digit bodies.</summary>
[Fact]
public void ChecksSixAndSevenDigitBodies()
{
    Assert.Null(Id.Validate("1.234.567-2"));
    Assert.Null(Id.Validate("123.456-1"));
    Assert.Equal(E.Checksum, Id.Validate("123.456-2"));
}

// ==== ecuador-cedula-de-identidad
private static E? ValidateCompact(string s)
{
    // A cédula is exactly ten digits.
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    var province = Field(s[..2]);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5)
    {
        return E.Structure;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum = 0;
    for (var i = 0; i < 9; i++)
    {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        var product = d[i] * (i % 2 == 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - (sum % 10)) % 10 == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks province abroad and person digit.</summary>
[Fact]
public void ChecksProvinceAbroadAndPersonDigit()
{
    Assert.Null(Id.Validate("1710034065"));
    Assert.Null(Id.Validate("3010034068"));
    Assert.Equal(E.Structure, Id.Validate("2510034065"));
    Assert.Equal(E.Structure, Id.Validate("1760034065"));
    Assert.Equal(E.Checksum, Id.Validate("1710034066"));
}

// ==== argentina-codigo-unico-de-identificacion-laboral
private static E? ValidateCompact(string s)
{
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (s[..2] is not ("20" or "23" or "24" or "27" or "30" or "33" or "34"))
    {
        return E.Structure;
    }
    var d = DigitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    var n = 11 - (WeightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    var check = n == 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("2012345678"));
    Assert.Equal(E.Structure, Id.Validate("00123456786"));
    Assert.Equal(E.Checksum, Id.Validate("30123456786"));
}

// ==== mexico-clave-unica-de-registro-de-poblacion
private static E? ValidateCompact(string s)
{
    // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
    // else (lower case, spaces, punctuation) is Characters.
    if (s.Length == 0)
    {
        return E.Characters;
    }
    foreach (var c in s)
    {
        if (c is not ((>= '0' and <= '9') or (>= 'A' and <= 'Z') or 'Ñ'))
        {
            return E.Characters;
        }
    }
    // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
    // (Every accepted character is a single UTF-16 unit, so the string length is that count.)
    if (s.Length != 18)
    {
        return E.Length;
    }
    // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
    // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
    if (s.Contains('Ñ'))
    {
        return E.Structure;
    }
    // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
    // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
    // consonants of the names (five letters together), 17 a digit or letter that tells apart
    // people with the same data (and marks the century), 18 the check digit.
    var shape = IsUpper(s[..4])
        && IsDigits(s[4..10])
        && s[10] is 'H' or 'M' or 'X'
        && IsUpper(s[11..16])
        && IsUpperAlnum(s[16..17])
        && s[17] is >= '0' and <= '9';
    // A character of the right kind in the wrong place is Structure.
    if (!shape)
    {
        return E.Structure;
    }
    // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
    // here, so 29 February is accepted for any year; an impossible day is Date.
    if (!IsMonthDay(Field(s[6..8]), Field(s[8..10])))
    {
        return E.Date;
    }
    // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
    // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
    static int Value(char c) => c switch
    {
        >= '0' and <= '9' => c - '0',
        >= 'A' and <= 'N' => c - 'A' + 10,
        _ => c - 'A' + 11,
    };
    // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
    var sum = 0;
    for (var i = 0; i < 17; i++)
    {
        sum += Value(s[i]) * (18 - i);
    }
    // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
    return (10 - (sum % 10)) % 10 == s[17] - '0' ? null : E.Checksum;
}
private static string CompactUnchecked(string value)
{
    // A CURP has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("GODE561231HDFRRN0"));
    Assert.Equal(E.Structure, Id.Validate("0ODE561231HDFRRN00"));
    Assert.Equal(E.Date, Id.Validate("GODE560231HDFRRN00"));
    Assert.Equal(E.Checksum, Id.Validate("AODE561231HDFRRN00"));
}

/// <summary>Checks sex letter and enye.</summary>
[Fact]
public void ChecksSexLetterAndEnye()
{
    Assert.Null(Id.Validate("GODE560229XDFRRN04"));
    Assert.Equal(E.Structure, Id.Validate("GODE561231\u00d1DFRRN00"));
    Assert.Equal(E.Structure, Id.Validate("GODE561231ZDFRRN00"));
}

// ==== south-africa-identity-number
private static E? ValidateCompact(string s)
{
    // A South African ID number is thirteen digits.
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!IsMonthDay(Field(s[2..4]), Field(s[4..6])))
    {
        return E.Date;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] is not ('0' or '1'))
    {
        return E.Structure;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("8001015009287"));
}

// ==== singapore-national-registration-identity-card
private static E? ValidateCompact(string s)
{
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.Length != 9)
    {
        return E.Length;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (s[0] is not ('S' or 'T' or 'F' or 'G') || !IsDigits(s[1..8]) || s[8] is not (>= 'A' and <= 'Z'))
    {
        return E.Structure;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    var offset = s[0] is 'T' or 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    var sum = WeightedSum(DigitsOf(s[1..8]), [2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    var table = s[0] is 'S' or 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == s[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("S1234567"));
    Assert.Equal(E.Structure, Id.Validate("01234567D"));
    Assert.Equal(E.Checksum, Id.Validate("F1234567D"));
}

// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private static E? ValidateCompact(string s)
{
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // One letter and nine digits: ten characters.
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (s[0] is not (>= 'A' and <= 'Z') || s[1] is not ('1' or '2' or '8' or '9') || !IsDigits(s[1..]))
    {
        return E.Structure;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const string letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    var code = Math.Max(letters.IndexOf(s[0], StringComparison.Ordinal), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    var d = DigitsOf(s[1..]);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    var sum = (code / 10) + (code % 10 * 9) + WeightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8];
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0123456789"));
    Assert.Equal(E.Checksum, Id.Validate("B123456789"));
}

// ==== nihon-kojin-bango
private static E? ValidateCompact(string s)
{
    // An Individual Number (My Number) is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // The first eleven digits, read from the right (the digit next to the check first), are
    // weighted 2 3 4 5 6 7 and then 2 3 4 5 6.
    var d = DigitsOf(s[..11]);
    Array.Reverse(d);
    var sum = WeightedSum(d, [2, 3, 4, 5, 6, 7, 2, 3, 4, 5, 6]);
    var remainder = sum % 11;
    // Remainders 0 and 1 would give 11 or 10, which do not fit one digit, so they map to 0.
    var check = remainder <= 1 ? 0 : 11 - remainder;
    // The twelfth digit must equal the computed check, else Checksum.
    return check == Number(s[11..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks remainders zero and one.</summary>
[Fact]
public void ChecksRemaindersZeroAndOne()
{
    Assert.Null(Id.Validate("1234 5678 9018"));
    Assert.Null(Id.Validate("100000000080"));
    Assert.Null(Id.Validate("100000000030"));
    Assert.Equal(E.Checksum, Id.Validate("1234 5678 9019"));
}

// ==== zhongguo-jumin-shenfenzheng-haoma
private static E? ValidateCompact(string s)
{
    // Character set: all digits, except that the last character (the check) may be X, which
    // stands for the value 10. Lower-case x or any other character is Characters.
    var shape = s.Length > 0
        && (s.Length == 1 || IsDigits(s[..^1]))
        && (s[^1] is (>= '0' and <= '9') or 'X');
    if (!shape)
    {
        return E.Characters;
    }
    // Only the current 18-character form is accepted (the old 15-digit form is not); else Length.
    if (s.Length != 18)
    {
        return E.Length;
    }
    // Digits 1-6 are the administrative region code. Digits 7-14 are the birth date with a
    // full four-digit year (7-10 year, 11-12 month, 13-14 day), so leap years can be checked
    // exactly; a date that does not exist is Date.
    if (!IsCalendarDate(Field(s[6..10]), Field(s[10..12]), Field(s[12..14])))
    {
        return E.Date;
    }
    // Digits 15-17 are a sequence number (odd for men, even for women), not checked. ISO 7064
    // MOD 11-2 weights for the first 17 digits: 2^(17-i) mod 11 for position i from the left.
    int[] weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // The weighted sum modulo 11 selects the check character.
    var index = WeightedSum(DigitsOf(s[..17]), weights) % 11;
    // Table 10X98765432: remainder 0 gives 1, 1 gives 0, 2 gives X (10), and 3 to 10 give 9
    // down to 2. The selected character must equal the 18th, else Checksum.
    return "10X98765432"[index] == s[17] ? null : E.Checksum;
}
private static string CompactUnchecked(string value)
{
    // The number has no separators to strip, so the value is used exactly as given.
    return value;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("01010519491231002X"));
}

/// <summary>Checks check x and leap years.</summary>
[Fact]
public void ChecksCheckXAndLeapYears()
{
    Assert.Null(Id.Validate("11010519491231002X"));
    Assert.Null(Id.Validate("110105200002290021"));
    Assert.Equal(E.Date, Id.Validate("11010519000229002X"));
    Assert.Equal(E.Characters, Id.Validate("11010519491231002x"));
    Assert.Equal(E.Length, Id.Validate("110105491231002"));
}

// ==== yisrael-teudat-zehut
private static E? ValidateCompact(string s)
{
    // The full nine-digit form, including leading zeros, is required.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    var d = DigitsOf(s);
    var total = 0;
    for (var i = 0; i < d.Length; i++)
    {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        var product = d[i] * (i % 2 == 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks nine digits and luhn.</summary>
[Fact]
public void ChecksNineDigitsAndLuhn()
{
    Assert.Null(Id.Validate("000000018"));
    Assert.Equal(E.Length, Id.Validate("18"));
    Assert.Equal(E.Checksum, Id.Validate("000000019"));
}

// ==== iran-kod-e-melli
private static E? ValidateCompact(string s)
{
    // A national code is ten digits (the first three identify the issuing office).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    var same = true;
    foreach (var c in s)
    {
        same &= c == s[0];
    }
    if (same)
    {
        return E.Structure;
    }
    var d = DigitsOf(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    var check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks repeated digits and low remainders.</summary>
[Fact]
public void ChecksRepeatedDigitsAndLowRemainders()
{
    Assert.Null(Id.Validate("0499370899"));
    Assert.Null(Id.Validate("0499370090"));
    Assert.Null(Id.Validate("0499370041"));
    Assert.Equal(E.Structure, Id.Validate("1111111111"));
    Assert.Equal(E.Checksum, Id.Validate("0499370890"));
}

// ==== al-imarat-raqm-al-huwiyah
private static E? ValidateCompact(string s)
{
    // An Emirates ID number is fifteen digits: 784, a four-digit year, seven digits and a check.
    if (CheckDigits(s, 15) is { } shape)
    {
        return shape;
    }
    // 784 is the ISO 3166-1 numeric code of the United Arab Emirates; every number starts with
    // it, so any other prefix is Structure.
    if (!s.StartsWith("784", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // The fifteenth digit is a Luhn check over the whole number; failure is Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("084198012345678"));
    Assert.Equal(E.Checksum, Id.Validate("784098012345678"));
}

// ==== hong-kong-identity-card
private static E? ValidateCompact(string s)
{
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The number of leading letters: one for most cards, two for some later series.
    var letters = 0;
    while (letters < s.Length && s[letters] is >= 'A' and <= 'Z')
    {
        letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    var shape = letters >= 1
        && letters <= 2
        && s.Length == letters + 7
        && IsDigits(s[letters..(letters + 6)])
        && s[^1] is (>= '0' and <= '9') or 'A';
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape)
    {
        return s.Length is >= 8 and <= 9 ? E.Structure : E.Length;
    }
    // Letter values: A is 10 through Z at 35.
    static int Letter(char c) => c - 'A' + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    var values = new int[8];
    values[0] = letters == 1 ? 36 : Letter(s[0]);
    values[1] = Letter(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    DigitsOf(s[letters..(letters + 6)]).CopyTo(values, 2);
    // The eight values are weighted 9 down to 2 from the left.
    var sum = WeightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    var n = 11 - (sum % 11);
    var expected = n switch
    {
        11 => '0',
        10 => 'A',
        _ => (char)('0' + n),
    };
    // The computed character must equal the last character, else Checksum.
    return expected == s[^1] ? null : E.Checksum;
}
private static string CompactUnchecked(string value)
{
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return StripSeparators(value)
        .Replace("(", string.Empty, StringComparison.Ordinal)
        .Replace(")", string.Empty, StringComparison.Ordinal);
}
// TESTS
/// <summary>Checks one and two letter prefixes.</summary>
[Fact]
public void ChecksOneAndTwoLetterPrefixes()
{
    Assert.Null(Id.Validate("A123456(3)"));
    Assert.Null(Id.Validate("AB123402(A)"));
    Assert.Null(Id.Validate("A123404(0)"));
    Assert.Equal(E.Structure, Id.Validate("ABC12345(6)"));
    Assert.Equal(E.Structure, Id.Validate("A123456(B)"));
    Assert.Equal(E.Checksum, Id.Validate("A123456(4)"));
}

// ==== prathet-thai-lek-prajam-tua-prachachon
private static E? ValidateCompact(string s)
{
    // A Thai national ID number is thirteen digits (the first gives the person's category).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // The first twelve digits are weighted 13 down to 2 from the left.
    var sum = WeightedSum(d, [13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the sum modulo 11, then modulo 10 so 10 becomes 0 and 11 becomes 1.
    // It must equal the thirteenth digit, else Checksum.
    return (11 - (sum % 11)) % 10 == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("0101700203514"));
}

// ==== australia-individual-healthcare-identifier
private static E? ValidateCompact(string s)
{
    // An IHI is sixteen digits, in the same format as a card number.
    if (CheckDigits(s, 16) is { } shape)
    {
        return shape;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.StartsWith("800360", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("800360876543210"));
    Assert.Equal(E.Structure, Id.Validate("0003608765432109"));
    Assert.Equal(E.Checksum, Id.Validate("8003600765432109"));
}

// ==== united-states-social-security-number
private static E? ValidateCompact(string s)
{
    // An SSN is nine digits.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Digits 1-3 are the area number.
    var area = Field(s[..3]);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s[3..5] == "00" || s[5..] == "0000")
    {
        return E.Structure;
    }
    return null;
}
// TESTS
/// <summary>Checks excluded area group and serial.</summary>
[Fact]
public void ChecksExcludedAreaGroupAndSerial()
{
    Assert.Null(Id.Validate("123-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("000-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("666-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("900-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("123-00-6789"));
    Assert.Equal(E.Structure, Id.Validate("123-45-0000"));
}

// ==== qazaqstan-zheke-saikestendiru-nomiri
private static E? ValidateCompact(string s)
{
    // An IIN is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6)
    {
        return E.Structure;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    var century = 1800 + ((d[6] - 1) / 2 * 100);
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!IsCalendarDate(century + Field(s[..2]), Field(s[2..4]), Field(s[4..6])))
    {
        return E.Date;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    var check = WeightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10)
    {
        check = WeightedSum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("050101300016"));
}

// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private static E? ValidateCompact(string s)
{
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // C# integers are signed, so the negative first weight needs no special type.
    var d = DigitsOf(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    var sum = WeightedSum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7]);
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return (((sum % 11) + 11) % 11) % 10 == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("300632185"));
    Assert.Equal(E.Checksum, Id.Validate("0006321856"));
}

// ==== as-saudiyah-raqm-al-huwiyah-al-wataniyah
private static E? ValidateCompact(string s)
{
    // Both the national ID and the iqama are ten digits.
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // The first digit is the holder type: 1 for a Saudi citizen, 2 for a resident. Other
    // leading digits are not issued, so they are Structure.
    if (!s.StartsWith('1') && !s.StartsWith('2'))
    {
        return E.Structure;
    }
    // The tenth digit is a Luhn check over the whole number; failure is Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0000000008"));
    Assert.Equal(E.Checksum, Id.Validate("2000000008"));
}

// ==== malaysia-kad-pengenalan
private static E? ValidateCompact(string s)
{
    // A MyKad number is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return IsMonthDay(Field(s[2..4]), Field(s[4..6])) ? null : E.Date;
}
// TESTS
/// <summary>Checks month day and leap day.</summary>
[Fact]
public void ChecksMonthDayAndLeapDay()
{
    Assert.Null(Id.Validate("800101-14-5678"));
    Assert.Null(Id.Validate("990229-14-5678"));
    Assert.Equal(E.Date, Id.Validate("800230-14-5678"));
}

// ==== indonesia-nomor-induk-kependudukan
private static E? ValidateCompact(string s)
{
    // A NIK is sixteen digits.
    if (CheckDigits(s, 16) is { } shape)
    {
        return shape;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.StartsWith("00", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    var day = Field(s[6..8]);
    if (day > 40)
    {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return IsMonthDay(Field(s[8..10]), day) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0071014501800001"));
}
