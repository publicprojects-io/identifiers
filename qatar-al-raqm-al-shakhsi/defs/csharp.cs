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
