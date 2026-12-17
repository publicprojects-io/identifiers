// ==== al-jazair-al-raqm-al-tarifi-al-watani
private static E? ValidateCompact(string s)
{
    // Format only: eighteen digits. The control key is not checked because its algorithm is
    // not published.
    return CheckDigits(s, 18);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("10900160123456001"));
}

// ==== al-kuwayt-al-raqm-al-madani
private static E? ValidateCompact(string s)
{
    // A Civil ID number is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // The first digit is the century of birth: 2 is the 1900s and 3 the 2000s. Anything else
    // is a Structure error.
    if (d[0] is not (2 or 3))
    {
        return E.Structure;
    }
    // Map 2 to 1900 and 3 to 2000.
    var century = 1700 + d[0] * 100;
    // Digits 1-6 are YYMMDD; with the century known the whole date is checked, else Date.
    if (!IsCalendarDate(century + Field(s[1..3]), Field(s[3..5]), Field(s[5..7])))
    {
        return E.Date;
    }
    // The first eleven digits weighted 2 1 6 3 7 9 10 5 8 4 2, modulo 11, subtracted from 11.
    var check = 11 - WeightedSum(d, [2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]) % 11;
    // A check of 10 or 11 does not fit one digit and is never issued; otherwise the twelfth
    // digit must equal it. Either failure is Checksum.
    return check < 10 && check == d[11] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("29001150123"));
    Assert.Equal(E.Structure, Id.Validate("190011501239"));
    Assert.Equal(E.Date, Id.Validate("290013501239"));
    Assert.Equal(E.Checksum, Id.Validate("290011501238"));
    Assert.Null(Id.Validate("290011501247"));
    Assert.Equal(E.Structure, Id.Validate("000000000027"));
}

// ==== al-urdun-al-raqm-al-watani
private static E? ValidateCompact(string s)
{
    // Format only: ten digits. No check digit is applied because none is published.
    return CheckDigits(s, 10);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("957101234"));
}

// ==== angola-bilhete-de-identidade
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear once separators are removed.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Nine digits, two characters and three digits make fourteen.
    if (s.Length != 14)
    {
        return E.Length;
    }
    // Positions 0-8 and 11-13 are digits; positions 9-10 may be letters or digits (the law
    // calls them alphanumeric). A letter elsewhere is a Structure error.
    return IsDigits(s[..9]) && IsDigits(s[11..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("000000000LA00"));
    Assert.Equal(E.Structure, Id.Validate("00000000ALA000"));
    Assert.Equal(E.Structure, Id.Validate("000000000LA00A"));
    Assert.Null(Id.Validate("12345678901000"));
}

// ==== azerbaycan-ferdi-identifikasiya-nomresi
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // A FIN is exactly seven characters.
    if (s.Length != 7)
    {
        return E.Length;
    }
    // The letter O is never issued, to avoid confusion with the digit 0: Structure.
    return s.Contains('O') ? E.Structure : null;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("5VBK5V"));
    Assert.Equal(E.Structure, Id.Validate("5VBK5VO"));
    Assert.Null(Id.Validate("5VBK5V0"));
}

// ==== azerbaycan-vergi-odeyicisinin-eynilesdirme-nomresi
private static E? ValidateCompact(string s)
{
    // A VOEN is ten digits.
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // The tenth digit is the taxpayer type: 1 legal person, 2 natural person; else Structure.
    // The ninth digit is not checked because its algorithm is not published.
    return s[9] is '1' or '2' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("140005742"));
    Assert.Equal(E.Structure, Id.Validate("1400057423"));
    Assert.Null(Id.Validate("1525855852"));
}

// ==== bharat-ayushman-bharat-health-account-number
private static E? ValidateCompact(string s)
{
    // Format only: fourteen digits. No check digit is applied because none is published.
    return CheckDigits(s, 14);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1234567890123"));
}

// ==== bharat-permanent-account-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // A PAN is exactly ten characters.
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Positions 0-4 are letters, 5-8 digits and 9 a letter; anything else is Structure.
    if (!(IsUpper(s[..5]) && IsDigits(s[5..9]) && IsUpper(s[9..])))
    {
        return E.Structure;
    }
    // Position 3 is the holder's status, one of ten codes; the serial 0000 is never issued.
    // Either failure is Structure. The check letter is not checked.
    return "ABCFGHJLPT".Contains(s[3]) && Field(s[5..9]) != 0 ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("ABCPE1234"));
    Assert.Equal(E.Structure, Id.Validate("ABCPE12345"));
    Assert.Equal(E.Structure, Id.Validate("ABCXE1234F"));
    Assert.Equal(E.Structure, Id.Validate("ABCPE0000F"));
    Assert.Null(Id.Validate("ABCCE1234F"));
}

// ==== kenya-kra-personal-identification-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // A KRA PIN is exactly eleven characters.
    if (s.Length != 11)
    {
        return E.Length;
    }
    // Position 0 is A (individual) or P (entity), positions 1-9 digits and position 10 a
    // letter; anything else is Structure.
    return s[0] is 'A' or 'P' && IsDigits(s[1..10]) && s[10] is >= 'A' and <= 'Z' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("A12345678Z"));
    Assert.Equal(E.Structure, Id.Validate("B123456789Z"));
    Assert.Equal(E.Structure, Id.Validate("A1234567890"));
    Assert.Null(Id.Validate("P051234567Q"));
}

// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private static E? ValidateCompact(string s)
{
    // A personal identification number (PIN) is fourteen digits.
    if (CheckDigits(s, 14) is { } shape)
    {
        return shape;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (s[0] is not ('1' or '2'))
    {
        return E.Structure;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return IsCalendarDate(Field(s[5..9]), Field(s[3..5]), Field(s[1..3])) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("2150119901001"));
    Assert.Equal(E.Structure, Id.Validate("01501199010012"));
    Assert.Equal(E.Date, Id.Validate("23002199010012"));
    Assert.Null(Id.Validate("12902200050011"));
}

// ==== libya-al-raqm-al-watani
private static E? ValidateCompact(string s)
{
    // A national number is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] is not ('1' or '2'))
    {
        return E.Structure;
    }
    // Digits 1-4 are the year of birth, which must fall in 1900 to 2099, else Structure. The
    // check digit is not checked because its algorithm is not published.
    return Field(s[1..5]) is >= 1900 and <= 2099 ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("11980001234"));
    Assert.Equal(E.Structure, Id.Validate("319800012345"));
    Assert.Equal(E.Structure, Id.Validate("118800012345"));
    Assert.Null(Id.Validate("220050012345"));
}

// ==== mocambique-numero-unico-de-identificacao-tributaria
private static E? ValidateCompact(string s)
{
    // A NUIT is nine digits.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // The first eight digits weighted 8 9 4 5 6 7 8 9, modulo 11.
    var remainder = WeightedSum(d, [8, 9, 4, 5, 6, 7, 8, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder is the check digit. The ninth
    // digit must equal it, else Checksum.
    var check = remainder == 10 ? 1 : remainder;
    return check == d[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("12345678"));
    Assert.Equal(E.Checksum, Id.Validate("123456784"));
    Assert.Null(Id.Validate("401626638"));
    Assert.Null(Id.Validate("100000131"));
    Assert.Equal(E.Checksum, Id.Validate("100000130"));
}

// ==== mongol-registriin-dugaar
private static E? ValidateCompact(string s)
{
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const string Letters = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    static bool Letter(char c) => Letters.Contains(c);
    static bool Digit(char c) => c is >= '0' and <= '9';
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters. Every allowed character is a single UTF-16
    // unit, so a surrogate (half of any character outside the BMP) fails here too.
    if (s.Length == 0)
    {
        return E.Characters;
    }
    foreach (var c in s)
    {
        if (!(Digit(c) || Letter(c)))
        {
            return E.Characters;
        }
    }
    // Two letters and eight digits: ten characters (not bytes), else Length. After the check
    // above each character is one UTF-16 unit, so the string length counts characters.
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!(Letter(s[0]) && Letter(s[1]) && IsDigits(s[2..])))
    {
        return E.Structure;
    }
    // The eight digits, now ASCII, so positions are character positions.
    var d = s[2..];
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    var month = Field(d[2..4]);
    int year;
    if (month > 20)
    {
        year = 2000 + Field(d[..2]);
        month -= 20;
    }
    else
    {
        year = 1900 + Field(d[..2]);
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return IsCalendarDate(year, month, Field(d[4..6])) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("УБ9001011"));
    Assert.Equal(E.Structure, Id.Validate("У190010112"));
    Assert.Equal(E.Date, Id.Validate("УБ90130112"));
    Assert.Null(Id.Validate("ӨҮ02270934"));
    Assert.Equal(E.Characters, Id.Validate("уб90010112"));
    Assert.Equal(E.Characters, Id.Validate("UB90010112"));
}

// ==== pilipinas-philsys-card-number
private static E? ValidateCompact(string s)
{
    // Format only: sixteen digits. No check digit is applied because none is published.
    return CheckDigits(s, 16);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123456789012"));
}

// ==== qatar-al-raqm-al-shakhsi
private static E? ValidateCompact(string s)
{
    // A QID is eleven digits.
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // The first digit is the century of birth: 2 or 3; anything else is Structure.
    return s[0] is '2' or '3' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("2856341234"));
    Assert.Equal(E.Structure, Id.Validate("18563412345"));
}

// ==== sakartvelo-piradi-nomeri
private static E? ValidateCompact(string s)
{
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return CheckDigits(s, 11);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("0100101234"));
}

// ==== senegal-carte-d-identite-biometrique-cedeao
private static E? ValidateCompact(string s)
{
    // A card number is seventeen digits.
    if (CheckDigits(s, 17) is { } shape)
    {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    if (s[0] is not ('1' or '2'))
    {
        return E.Structure;
    }
    // Digits 3-10 are YYYYMMDD; an impossible date is Date. The check digit is not checked.
    return IsCalendarDate(Field(s[3..7]), Field(s[7..9]), Field(s[9..11])) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1011980011512345"));
    Assert.Equal(E.Structure, Id.Validate("30119800115123456"));
    Assert.Equal(E.Date, Id.Validate("10119800230123456"));
    Assert.Null(Id.Validate("21420000229000011"));
}

// ==== senegal-numero-d-identification-national
private static E? ValidateCompact(string s)
{
    // Thirteen digits, or fourteen with the differentiation index.
    if (CheckDigits(s, 13, 14) is { } shape)
    {
        return shape;
    }
    // The first digit is the sex: 1 male, 2 female; anything else is Structure.
    return s[0] is '1' or '2' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123419850123"));
    Assert.Equal(E.Structure, Id.Validate("3234198501234"));
    Assert.Null(Id.Validate("22341985012341"));
}

// ==== uganda-national-identification-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // A NIN is exactly fourteen characters.
    if (s.Length != 14)
    {
        return E.Length;
    }
    // Positions 0-1 are letters and 2-9 digits; positions 10-13 may be either. Anything else
    // is Structure.
    return IsUpper(s[..2]) && IsDigits(s[2..10]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("CM90123456ABC"));
    Assert.Equal(E.Structure, Id.Validate("C190123456ABCD"));
    Assert.Equal(E.Structure, Id.Validate("CM9012345AABCD"));
    Assert.Null(Id.Validate("CF85012345678X"));
}

// ==== zambia-national-registration-card-number
private static E? ValidateCompact(string s)
{
    // A National Registration Card number is nine digits once the slashes are removed.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // The last digit is the citizenship category, 1 to 3; anything else is Structure.
    return s[8] is >= '1' and <= '3' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("12345678"));
    Assert.Equal(E.Structure, Id.Validate("123456/78/4"));
    Assert.Null(Id.Validate("479974/11/3"));
}

// ==== zimbabwe-national-registration-number
private static E? ValidateCompact(string s)
{
    // The check letters in order of remainder, 0 to 22.
    const string Letters = "ZABCDEFGHJKLMNPQRSTVWXY";
    // Only digits and upper-case letters may appear once separators are removed.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Two office digits, six or seven serial digits, one letter and two district digits.
    if (s.Length is not (11 or 12))
    {
        return E.Length;
    }
    var n = s.Length;
    var letter = s[n - 3];
    // Everything but the third-last character is digits and that character is a letter, else
    // Structure.
    if (!(IsDigits(s[..(n - 3)]) && letter is >= 'A' and <= 'Z' && IsDigits(s[(n - 2)..])))
    {
        return E.Structure;
    }
    // The office code and serial as one number, modulo 23, indexes the letter table; a
    // different letter is Checksum.
    return Letters[Modulo(s[..(n - 3)], 23)] == letter ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("63123456B7"));
    Assert.Equal(E.Structure, Id.Validate("63123456778"));
    Assert.Equal(E.Checksum, Id.Validate("63-123456C78"));
    Assert.Null(Id.Validate("70-128273H70"));
    Assert.Null(Id.Validate("70-1282730L70"));
    Assert.Null(Id.Validate("08-123456S08"));
}
