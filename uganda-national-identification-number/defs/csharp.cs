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
