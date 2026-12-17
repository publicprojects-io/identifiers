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
