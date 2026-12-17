// ==== colombia-cedula-de-ciudadania
private static E? ValidateCompact(string s)
{
    // Format only: 6 to 10 digits once the dots are removed. There is no check digit.
    return CheckDigits(s, 6, 7, 8, 9, 10);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("10203040500"));
}
