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
