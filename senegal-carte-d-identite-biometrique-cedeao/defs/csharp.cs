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
