// ==== aotearoa-national-health-index
private static E? ValidateCompact(string s)
{
    // The NHI alphabet: the 24 letters A to Z without I and O (too easily read as 1 and 0).
    // A letter's position in this table, plus one, is its value in the checksum (A=1, Z=24).
    const string Letters = "ABCDEFGHJKLMNPQRSTUVWXYZ";
    // Anything other than digits and upper-case letters is a Characters error.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Both formats are exactly seven characters long; anything else is a Length error.
    if (s.Length != 7)
    {
        return E.Length;
    }
    // True when the character is one of the 24 NHI letters (so I and O are rejected).
    static bool Letter(char c) => Letters.Contains(c);
    // Both formats share the prefix: three NHI letters (0-2) then two digits (3-4). A wrong
    // character class here, or an I or O, is a Structure error.
    if (!(Letter(s[0]) && Letter(s[1]) && Letter(s[2]) && IsDigits(s[3..5])))
    {
        return E.Structure;
    }
    // New format AAANNAX: positions 5 and 6 are letters. Its Modulus-23 check letter mapping
    // is unconfirmed, so the shape alone is accepted and no check is applied.
    if (Letter(s[5]) && Letter(s[6]))
    {
        return null;
    }
    // Otherwise this must be the original format AAANNNC: positions 5 (digit) and 6 (check
    // digit) are digits. A mix such as one letter and one digit fits neither format.
    if (!IsDigits(s[5..7]))
    {
        return E.Structure;
    }
    // Value of one character: a letter is its 1-based position in Letters, a digit its face
    // value. Only letters and digits can reach here, so the digit branch only sees digits.
    static int Value(char c)
    {
        var i = Letters.IndexOf(c, StringComparison.Ordinal);
        return i >= 0 ? i + 1 : c - '0';
    }
    // Values of the six payload characters (positions 0-5), weighted 7 6 5 4 3 2, mod 11.
    var values = new int[6];
    for (var i = 0; i < 6; i++)
    {
        values[i] = Value(s[i]);
    }
    var remainder = WeightedSum(values, [7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 would need a check of 11, which cannot be written; such numbers are
    // never issued, so this is reported as a Checksum error.
    if (remainder == 0)
    {
        return E.Checksum;
    }
    // The check digit is 11 minus the remainder, with 10 written as 0 (hence the % 10); it
    // must equal the last digit, else a Checksum error.
    return (11 - remainder) % 10 == s[6] - '0' ? null : E.Checksum;
}
// TESTS
/// <summary>Checks the original format.</summary>
[Fact]
public void ChecksTheOriginalFormat()
{
    // A valid original-format number whose check digit matches.
    Assert.Null(Id.Validate("ZZZ0024"));
    // Another valid number with ordinary letters, from the published test range.
    Assert.Null(Id.Validate("ABC1235"));
    // The same payload as a valid number with a wrong final digit fails the check.
    Assert.Equal(E.Checksum, Id.Validate("ZZZ0017"));
    // The letter I is not in the NHI alphabet, so the shape is wrong.
    Assert.Equal(E.Structure, Id.Validate("ZZI0016"));
    // Lower-case letters are not accepted.
    Assert.Equal(E.Characters, Id.Validate("zzz0016"));
}
/// <summary>Accepts the new format shape.</summary>
[Fact]
public void AcceptsTheNewFormatShape()
{
    // AAANNAX: the new format is accepted on shape alone.
    Assert.Null(Id.Validate("ABC12DV"));
    // A letter then a digit at the end fits neither format.
    Assert.Equal(E.Structure, Id.Validate("ABC12D1"));
    // The letter O is excluded from the alphabet in the new format too.
    Assert.Equal(E.Structure, Id.Validate("ABC12OV"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("ZZZ001"));
}

// ==== brasil-cartao-nacional-de-saude
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters) and exactly fifteen of them (else Length).
    if (CheckDigits(s, 15) is { } shape)
    {
        return shape;
    }
    // The first digit tells the card type: 1 or 2 for a definitive card, 7, 8 or 9 for a
    // provisional one. Any other leading digit is not issued, so it is a Structure error.
    if (s[0] is not ('1' or '2' or '7' or '8' or '9'))
    {
        return E.Structure;
    }
    // Weights 15, 14, ..., 1 for positions 0 to 14; the check digit is folded into the sum.
    int[] weights = [15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1];
    // A valid CNS makes the weighted sum divisible by 11; otherwise a Checksum error.
    return WeightedSum(DigitsOf(s), weights) % 11 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks the weighted sum.</summary>
[Fact]
public void ChecksTheWeightedSum()
{
    // Changing the last digit of a valid number breaks the multiple-of-11 sum.
    Assert.Equal(E.Checksum, Id.Validate("700000000000006"));
    // A leading 3 is not a card type that is issued.
    Assert.Equal(E.Structure, Id.Validate("300000000000005"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("70000000000000"));
}

// ==== cesko-cestovni-pas
private static E? ValidateCompact(string s)
{
    // Format only: digits (else Characters), length 8 or 9 (else Length). No check digit is
    // applied because none is published.
    return CheckDigits(s, 8, 9);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1234567"));
}

// ==== kypros-national-passport-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The series letter fixes the expected length: E (pre-2010) is 7 characters, K
    // (biometric) is 9. Any other first character is not a known series: Structure.
    bool ok;
    if (s[0] == 'E')
    {
        ok = s.Length == 7;
    }
    else if (s[0] == 'K')
    {
        ok = s.Length == 9;
    }
    else
    {
        return E.Structure;
    }
    // A known series letter with the other series' length (or any other length) is Length.
    if (!ok)
    {
        return E.Length;
    }
    // Everything after the series letter must be digits. No check digit is applied because
    // none is published.
    return IsDigits(s[1..]) ? null : E.Structure;
}
// TESTS
/// <summary>Accepts both generations.</summary>
[Fact]
public void AcceptsBothGenerations()
{
    // An older E-series passport number of seven characters.
    Assert.Null(Id.Validate("E123456"));
    // An E-series number with the K-series length is rejected on length.
    Assert.Equal(E.Length, Id.Validate("E12345678"));
    // X is not a passport series letter.
    Assert.Equal(E.Structure, Id.Validate("X1234567"));
}

// ==== ellada-dematerialised-securities-system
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
    Assert.Equal(E.Length, Id.Validate("123456789"));
}

// ==== espana-tarjeta-sanitaria-individual
private static E? ValidateCompact(string s)
{
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.Length is >= 8 and <= 16 ? null : E.Length;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("00000000000000000000"));
}

// ==== eire-individual-health-identifier
private static E? ValidateCompact(string s)
{
    // Format only: ten digits. No check digit is applied because the HSE publishes none.
    return CheckDigits(s, 10);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123456789"));
}

// ==== liechtenstein-national-identity-card-number
private static E? ValidateCompact(string s)
{
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    return LettersThenDigits(s, 2, 8) is null ? null : LettersThenDigits(s, 2, 9);
}
/// <summary>
/// Checks that <paramref name="s"/> is exactly <paramref name="letters"/> upper-case letters
/// followed by <paramref name="digits"/> digits: a non-alphanumeric or lower-case character is
/// <c>Characters</c>, the wrong total length is <c>Length</c>, and letters and digits in the
/// wrong places are <c>Structure</c>.
/// </summary>
private static E? LettersThenDigits(string s, int letters, int digits)
{
    // Reject anything outside digits and upper-case letters first.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The total length is fixed by the layout.
    if (s.Length != letters + digits)
    {
        return E.Length;
    }
    // The prefix must be all letters and the rest all digits.
    return IsUpper(s[..letters]) && IsDigits(s[letters..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("ID0221435860"));
    Assert.Equal(E.Structure, Id.Validate("0D022143586"));
}

// ==== liechtenstein-passport-number
private static E? ValidateCompact(string s)
{
    // Format only: one letter then five digits. No check digit is applied because none is
    // published.
    return LettersThenDigits(s, 1, 5);
}
/// <summary>
/// Checks that <paramref name="s"/> is exactly <paramref name="letters"/> upper-case letters
/// followed by <paramref name="digits"/> digits: a non-alphanumeric or lower-case character is
/// <c>Characters</c>, the wrong total length is <c>Length</c>, and letters and digits in the
/// wrong places are <c>Structure</c>.
/// </summary>
private static E? LettersThenDigits(string s, int letters, int digits)
{
    // Reject anything outside digits and upper-case letters first.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The total length is fixed by the layout.
    if (s.Length != letters + digits)
    {
        return E.Length;
    }
    // The prefix must be all letters and the rest all digits.
    return IsUpper(s[..letters]) && IsDigits(s[letters..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("R0053"));
    Assert.Equal(E.Structure, Id.Validate("000536"));
}

// ==== portugal-passaporte
private static E? ValidateCompact(string s)
{
    // Format only: one letter then six digits. No check digit is applied because none is
    // published.
    return LettersThenDigits(s, 1, 6);
}
/// <summary>
/// Checks that <paramref name="s"/> is exactly <paramref name="letters"/> upper-case letters
/// followed by <paramref name="digits"/> digits: a non-alphanumeric or lower-case character is
/// <c>Characters</c>, the wrong total length is <c>Length</c>, and letters and digits in the
/// wrong places are <c>Structure</c>.
/// </summary>
private static E? LettersThenDigits(string s, int letters, int digits)
{
    // Reject anything outside digits and upper-case letters first.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The total length is fixed by the layout.
    if (s.Length != letters + digits)
    {
        return E.Length;
    }
    // The prefix must be all letters and the rest all digits.
    return IsUpper(s[..letters]) && IsDigits(s[letters..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("C12345"));
    Assert.Equal(E.Structure, Id.Validate("0123456"));
}

// ==== romania-pasaport
private static E? ValidateCompact(string s)
{
    // Format only: two letters then six digits. No check digit is applied because none is
    // published.
    return LettersThenDigits(s, 2, 6);
}
/// <summary>
/// Checks that <paramref name="s"/> is exactly <paramref name="letters"/> upper-case letters
/// followed by <paramref name="digits"/> digits: a non-alphanumeric or lower-case character is
/// <c>Characters</c>, the wrong total length is <c>Length</c>, and letters and digits in the
/// wrong places are <c>Structure</c>.
/// </summary>
private static E? LettersThenDigits(string s, int letters, int digits)
{
    // Reject anything outside digits and upper-case letters first.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The total length is fixed by the layout.
    if (s.Length != letters + digits)
    {
        return E.Length;
    }
    // The prefix must be all letters and the rest all digits.
    return IsUpper(s[..letters]) && IsDigits(s[letters..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("AB12345"));
    Assert.Equal(E.Structure, Id.Validate("0B123456"));
}

// ==== slovensko-pas
private static E? ValidateCompact(string s)
{
    // Format only: two letters then seven digits. No check digit is applied because none is
    // published.
    return LettersThenDigits(s, 2, 7);
}
/// <summary>
/// Checks that <paramref name="s"/> is exactly <paramref name="letters"/> upper-case letters
/// followed by <paramref name="digits"/> digits: a non-alphanumeric or lower-case character is
/// <c>Characters</c>, the wrong total length is <c>Length</c>, and letters and digits in the
/// wrong places are <c>Structure</c>.
/// </summary>
private static E? LettersThenDigits(string s, int letters, int digits)
{
    // Reject anything outside digits and upper-case letters first.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The total length is fixed by the layout.
    if (s.Length != letters + digits)
    {
        return E.Length;
    }
    // The prefix must be all letters and the rest all digits.
    return IsUpper(s[..letters]) && IsDigits(s[letters..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("AB123456"));
    Assert.Equal(E.Structure, Id.Validate("0B1234567"));
}

// ==== lietuva-pasas
private static E? ValidateCompact(string s)
{
    // Format only: eight digits. No check digit is applied because none is published.
    return CheckDigits(s, 8);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1234567"));
}

// ==== malta-national-identification-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear; anything else is a Characters error.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Seven digits plus one suffix letter make eight characters.
    if (s.Length != 8)
    {
        return E.Length;
    }
    // Positions 0-6 must be digits and position 7 one of the eight registration suffix
    // letters; any other letter there is a Structure error. No check digit is applied because
    // none is published.
    return IsDigits(s[..7]) && "ABGHLMPZ".Contains(s[7]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("0123456"));
    Assert.Equal(E.Structure, Id.Validate("A123456M"));
}

// ==== malta-passport-number
private static E? ValidateCompact(string s)
{
    // Format only: seven digits. No check digit is applied because none is published.
    return CheckDigits(s, 7);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123456"));
}

// ==== nederland-paspoort-nummer
private static E? ValidateCompact(string s)
{
    // Dutch passports and identity cards share one document-number layout.
    return DutchDocumentNumber(s);
}
/// <summary>
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
/// <c>Characters</c> or <c>Length</c>), two letters first, a digit last, and no letter O
/// anywhere (else <c>Structure</c>). No check digit is published, so none is applied.
/// </summary>
private static E? DutchDocumentNumber(string s)
{
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The document number is always nine characters.
    if (s.Length != 9)
    {
        return E.Length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    var shape = IsUpper(s[..2]) && s[8] is >= '0' and <= '9' && !s.Contains('O');
    // Any deviation from that layout is a Structure error.
    return shape ? null : E.Structure;
}
// TESTS
/// <summary>Rejects the letter O.</summary>
[Fact]
public void RejectsTheLetterO()
{
    // The letter O is never used in a document number.
    Assert.Equal(E.Structure, Id.Validate("SPOCI2014"));
    // The second character must be a letter, not a digit.
    Assert.Equal(E.Structure, Id.Validate("S1ECI2014"));
    // The last character must be a digit.
    Assert.Equal(E.Structure, Id.Validate("SPECI201X"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("SPECI201"));
}

// ==== nederland-identiteitskaart-nummer
private static E? ValidateCompact(string s)
{
    // Identity cards use the same document-number layout as Dutch passports.
    return DutchDocumentNumber(s);
}
/// <summary>
/// Checks the Dutch travel-document number layout: nine digits or upper-case letters (else
/// <c>Characters</c> or <c>Length</c>), two letters first, a digit last, and no letter O
/// anywhere (else <c>Structure</c>). No check digit is published, so none is applied.
/// </summary>
private static E? DutchDocumentNumber(string s)
{
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The document number is always nine characters.
    if (s.Length != 9)
    {
        return E.Length;
    }
    // Positions 0-1 are letters, position 8 is a digit, positions 2-7 may be either; the
    // letter O is never issued so it cannot be confused with the digit 0.
    var shape = IsUpper(s[..2]) && s[8] is >= '0' and <= '9' && !s.Contains('O');
    // Any deviation from that layout is a Structure error.
    return shape ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("IZR12345"));
    Assert.Equal(E.Structure, Id.Validate("0ZR123456"));
}

// ==== pilipinas-philhealth-identification-number
private static E? ValidateCompact(string s)
{
    // Format only: twelve digits. No check digit is applied because PhilHealth publishes none.
    return CheckDigits(s, 12);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("12345678901"));
}

// ==== hanguk-jumin-deungnok-beonho
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters), thirteen of them (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    var century = s[6] switch
    {
        '9' or '0' => 1800,
        '1' or '2' or '5' or '6' => 1900,
        _ => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    return IsCalendarDate(century + Field(s[0..2]), Field(s[2..4]), Field(s[4..6])) ? null : E.Date;
}
// TESTS
/// <summary>Uses the century digit.</summary>
[Fact]
public void UsesTheCenturyDigit()
{
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    Assert.Null(Id.Validate("000229-3000000"));
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    Assert.Equal(E.Date, Id.Validate("000229-1000000"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("800101123456"));
}

// ==== misr-al-raqm-al-qawmi
private static E? ValidateCompact(string s)
{
    // Governorate codes used in the national ID: 01-04 are the urban governorates (Cairo,
    // Alexandria, Port Said, Suez), 11-19 Lower Egypt, 21-29 Upper Egypt, 31-35 the frontier
    // governorates, and 88 for people born abroad.
    int[] governorates =
    [
        1, 2, 3, 4, 11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 23, 24, 25, 26, 27, 28, 29, 31, 32,
        33, 34, 35, 88,
    ];
    // Digits only (else Characters), fourteen of them (else Length).
    if (CheckDigits(s, 14) is { } shape)
    {
        return shape;
    }
    // Position 0 is the century of birth: 2 for 1900-1999, 3 for 2000-2099. Other values are
    // not issued, so they are a Structure error.
    int century;
    if (s[0] == '2')
    {
        century = 1900;
    }
    else if (s[0] == '3')
    {
        century = 2000;
    }
    else
    {
        return E.Structure;
    }
    // Positions 1-6 are YYMMDD; combined with the century they must be a real date.
    if (!IsCalendarDate(century + Field(s[1..3]), Field(s[3..5]), Field(s[5..7])))
    {
        return E.Date;
    }
    // Positions 7-8 are the governorate of birth, which must be in the table. The serial
    // (9-12) is free and the final digit is not checked because its algorithm is unpublished.
    return Array.IndexOf(governorates, Field(s[7..9])) >= 0 ? null : E.Structure;
}
// TESTS
/// <summary>Checks century, date and governorate.</summary>
[Fact]
public void ChecksCenturyDateAndGovernorate()
{
    // Century digit 1 is not issued.
    Assert.Equal(E.Structure, Id.Validate("19001011234567"));
    // 30 February 1990 is not a real date.
    Assert.Equal(E.Date, Id.Validate("29002301234567"));
    // Governorate 99 does not exist.
    Assert.Equal(E.Structure, Id.Validate("29001019934567"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("2900101123456"));
}

// ==== viet-nam-can-cuoc-cong-dan
private static E? ValidateCompact(string s)
{
    // Format only: twelve digits. No check digit is applied because none is published.
    return CheckDigits(s, 12);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("00108012345"));
}

// ==== pakistan-computerized-national-identity-card
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters), thirteen of them (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Position 0 is the province code of the locality, 1 to 7; 0, 8 and 9 are not used, so
    // they are a Structure error. There is no check digit to apply.
    return s[0] is >= '1' and <= '7' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("352021234567"));
    Assert.Equal(E.Structure, Id.Validate("0520212345671"));
}

// ==== colombia-cedula-de-ciudadania
private static E? ValidateCompact(string s)
{
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return CheckDigits(s, 6, 7, 8, 9, 10);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("10203040500"));
}

// ==== nigeria-national-identification-number
private static E? ValidateCompact(string s)
{
    // Format only: eleven digits. No check digit is applied because none is published.
    return CheckDigits(s, 11);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1234567890"));
}

// ==== peru-documento-nacional-de-identidad
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (s.Length != 8 && s.Length != 9)
    {
        return E.Length;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!IsDigits(s[..8]))
    {
        return E.Characters;
    }
    // Without the optional check character there is nothing more to verify.
    if (s.Length == 8)
    {
        return null;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    var r = WeightedSum(DigitsOf(s[..8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    var check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return "65432110987"[r] == check || "KJIHGFEDCBA"[r] == check ? null : E.Checksum;
}
// TESTS
/// <summary>Accepts with or without the check character.</summary>
[Fact]
public void AcceptsWithOrWithoutTheCheckCharacter()
{
    // The bare eight-digit number has no check to fail.
    Assert.Null(Id.Validate("10117410"));
    // The letter form of the check character is accepted (G pairs with digit 2).
    Assert.Null(Id.Validate("10117410-G"));
    // A wrong check digit is rejected.
    Assert.Equal(E.Checksum, Id.Validate("10117410-3"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1011741020"));
}

// ==== republica-dominicana-cedula-de-identidad-y-electoral
private static E? ValidateCompact(string s)
{
    // Format only: eleven digits. The Luhn check is not enforced here because some valid early
    // cédulas fail it; LuhnCheckPasses exposes it as an advisory check instead.
    return CheckDigits(s, 11);
}
/// <summary>
/// True when the cédula, separators ignored, passes the Luhn check. A failure is a warning,
/// not a rejection: a few early numbers fail it and are still valid.
/// </summary>
/// <param name="value">The cédula as written, with or without dashes.</param>
/// <returns><c>true</c> when the eleven digits pass the Luhn check.</returns>
/// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
/// <example>
/// <code>
/// RepublicaDominicanaCedulaDeIdentidadYElectoral.LuhnCheckPasses("001-1391820-5"); // true
/// </code>
/// </example>
public static bool LuhnCheckPasses(string value)
{
    // Strip the dashes, then run the standard Luhn check over all eleven digits.
    return LuhnValid(Compact(value));
}
// TESTS
/// <summary>The Luhn check is advisory.</summary>
[Fact]
public void LuhnIsAdvisory()
{
    // A number failing Luhn is still accepted by validate.
    Assert.Null(Id.Validate("001-1391820-4"));
    // The advisory check reports the Luhn failure.
    Assert.False(Id.LuhnCheckPasses("001-1391820-4"));
    // The documented example passes, while empty or non-digit strings fail.
    Assert.True(Id.LuhnCheckPasses("001-1391820-5"));
    Assert.False(Id.LuhnCheckPasses(""));
    Assert.False(Id.LuhnCheckPasses("001-1391820-A"));
    Assert.Throws<ArgumentNullException>(() => Id.LuhnCheckPasses(null!));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("0011391820"));
}

// ==== costa-rica-cedula-de-identidad
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if (CheckDigits(s, 9, 10) is { } shape)
    {
        return shape;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    var t = s;
    if (t.Length == 10)
    {
        if (!t.StartsWith('0'))
        {
            return E.Structure;
        }
        t = t[1..];
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return t.StartsWith('0') ? E.Structure : null;
}
/// <summary>
/// The dashed form P-TTTT-AAAA with each part zero-padded, or any other form with its
/// separators removed.
/// </summary>
private static string CompactUnchecked(string value)
{
    // Trim white space as Rust's str::trim does (the Unicode White_Space set), listed
    // explicitly so the set does not depend on the runtime's own white-space table.
    char[] whiteSpace =
    [
        '\t', '\n', '\v', '\f', '\r', ' ', (char)0x0085, (char)0x00A0, (char)0x1680, (char)0x2000,
        (char)0x2001, (char)0x2002, (char)0x2003, (char)0x2004, (char)0x2005, (char)0x2006,
        (char)0x2007, (char)0x2008, (char)0x2009, (char)0x200A, (char)0x2028, (char)0x2029,
        (char)0x202F, (char)0x205F, (char)0x3000,
    ];
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    var parts = value.Trim(whiteSpace).Split('-');
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts.Length == 3 && IsDigits(parts[0]) && IsDigits(parts[1]) && IsDigits(parts[2])
        && parts[0].Length == 1 && parts[1].Length <= 4 && parts[2].Length <= 4)
    {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return parts[0] + parts[1].PadLeft(4, '0') + parts[2].PadLeft(4, '0');
    }
    // Any other written form: just remove separators and let ValidateCompact judge it.
    return StripSeparators(value);
}
// TESTS
/// <summary>Reads the dashed form.</summary>
[Fact]
public void ReadsTheDashedForm()
{
    // The dashed form with short parts is zero-padded to nine digits.
    Assert.Equal("106130584", Id.Compact("1-613-584"));
    // That padded form is then accepted.
    Assert.Null(Id.Validate("1-613-584"));
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    Assert.Equal("106130584", Id.Compact("\u00a01-613-584\u3000"));
    Assert.Null(Id.Validate("\u00a01-613-584\u3000"));
    Assert.Equal(E.Characters, Id.Validate("\u001c1-613-584"));
    // The ten-digit form with a leading zero is accepted.
    Assert.Null(Id.Validate("0106130584"));
    // After the leading zero is dropped, province 0 remains, which does not exist.
    Assert.Equal(E.Structure, Id.Validate("0006130584"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("10613058"));
}

// ==== guatemala-codigo-unico-de-identificacion
private static E? ValidateCompact(string s)
{
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    int[] municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    var department = Field(s[9..11]);
    var municipality = Field(s[11..13]);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > municipalities.Length)
    {
        return E.Structure;
    }
    var count = municipalities[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    return municipality >= 1 && municipality <= count ? null : E.Structure;
}
// TESTS
/// <summary>Checks department and municipality.</summary>
[Fact]
public void ChecksDepartmentAndMunicipality()
{
    // Department 23 does not exist.
    Assert.Equal(E.Structure, Id.Validate("2643138602301"));
    // Department 01 has only 17 municipalities, so 18 is out of range.
    Assert.Equal(E.Structure, Id.Validate("2643138600118"));
    // Municipality 17, the last one in department 01, is accepted.
    Assert.Null(Id.Validate("2643138600117"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("264313860010"));
}

// ==== mauritius-national-identity-card-number
private static E? ValidateCompact(string s)
{
    // The checksum alphabet: a character's value is its index here (0-9 then A=10 to Z=35).
    // Only the first 17 entries (0-9, A-G) can appear as a check character.
    const string Alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    // Only digits and upper-case letters may appear.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Letter + DDMMYY + six-digit serial + check character = 14.
    if (s.Length != 14)
    {
        return E.Length;
    }
    // Position 0 is the surname initial (a letter); positions 1-12 (date and serial) are
    // digits. Anything else is a Structure error.
    if (s[0] is < 'A' or > 'Z' || !IsDigits(s[1..13]))
    {
        return E.Structure;
    }
    // Positions 1-2 are the day and 3-4 the month. The century of YY is unknown, so only the
    // month-day pair is checked (29 February always allowed); else a Date error.
    if (!IsMonthDay(Field(s[3..5]), Field(s[1..3])))
    {
        return E.Date;
    }
    // Value of a character: its index in Alphabet (always found, since s is upper alnum).
    static int Value(char c) => Math.Max(Alphabet.IndexOf(c, StringComparison.Ordinal), 0);
    // Weighted sum of positions 0-12 with weights 14 down to 2.
    var sum = 0;
    for (var i = 0; i < 13; i++)
    {
        sum += Value(s[i]) * (14 - i);
    }
    // The check index is (17 - sum mod 17) mod 17, so a sum divisible by 17 gives 0, not 17.
    var index = (17 - (sum % 17)) % 17;
    // The last character (position 13) must be Alphabet[index], else a Checksum error.
    return Alphabet[index] == s[13] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks the date and the check character.</summary>
[Fact]
public void ChecksDateAndCheckCharacter()
{
    // A wrong check character is rejected.
    Assert.Equal(E.Checksum, Id.Validate("J0101801234566"));
    // Day 32 is not a real day of the month.
    Assert.Equal(E.Date, Id.Validate("J3201801234565"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("J010180123456"));
    Assert.Equal(E.Structure, Id.Validate("00101801234565"));
}

// ==== ghana-card-personal-identification-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear once the hyphens are removed.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Three letters + 8 to 10 digits + one check character gives 12 to 14 characters.
    if (s.Length is < 12 or > 14)
    {
        return E.Length;
    }
    // Positions 0-2 are the country prefix (letters) and everything up to the last character
    // is digits. The final character is left unchecked because its algorithm is unpublished.
    return IsUpper(s[..3]) && IsDigits(s[3..^1]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("00000000000000000000"));
    Assert.Equal(E.Structure, Id.Validate("0HA1234567891"));
}

// ==== ityopya-fayda-identification-number
private static E? ValidateCompact(string s)
{
    // Format only: twelve digits. No check digit is applied because none is published.
    return CheckDigits(s, 12);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("12345678901"));
}

// ==== bangladesh-national-identity-card
private static E? ValidateCompact(string s)
{
    // Format only: 10, 13 or 17 digits, one per card generation. No check digit is applied
    // because none is published.
    return CheckDigits(s, 10, 13, 17);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123456789"));
}

// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters), fourteen of them (else Length).
    if (CheckDigits(s, 14) is { } shape)
    {
        return shape;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    return s[0] is >= '1' and <= '6' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("3123456789012"));
    Assert.Equal(E.Structure, Id.Validate("01234567890123"));
}

// ==== sri-lanka-national-identity-card
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (the old form ends in V or X).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Pick out the three-digit day-of-year field according to the form:
    // old form (10): YY at 0-1, day at 2-4, then serial, check digit and V/X at position 9;
    // new form (12): YYYY at 0-3, day at 4-6. A right length with the wrong shape is Structure;
    // any other length is Length.
    int day;
    if (s.Length == 10 && IsDigits(s[..9]) && s[9] is 'V' or 'X')
    {
        day = Field(s[2..5]);
    }
    else if (s.Length == 12 && IsDigits(s))
    {
        day = Field(s[4..7]);
    }
    else if (s.Length is 10 or 12)
    {
        return E.Structure;
    }
    else
    {
        return E.Length;
    }
    // The day is 1-366 for a man or 501-866 for a woman (500 added); anything else is a Date
    // error. No check digit is applied because none is published.
    return day is (>= 1 and <= 366) or (>= 501 and <= 866) ? null : E.Date;
}
// TESTS
/// <summary>Accepts both forms.</summary>
[Fact]
public void AcceptsBothForms()
{
    // The twelve-digit form issued since 2016.
    Assert.Null(Id.Validate("197419202757"));
    // Day 399 falls between the male and female ranges.
    Assert.Equal(E.Date, Id.Validate("743992757V"));
    // The old form must end in V or X.
    Assert.Equal(E.Structure, Id.Validate("742192757Q"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("742192757"));
}
