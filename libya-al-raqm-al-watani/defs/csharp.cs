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
