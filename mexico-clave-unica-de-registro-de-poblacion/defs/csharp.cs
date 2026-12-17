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
