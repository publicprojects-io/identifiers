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
