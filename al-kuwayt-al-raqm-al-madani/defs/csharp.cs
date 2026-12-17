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
