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
