// ==== sakartvelo-piradi-nomeri
private static E? ValidateCompact(string s)
{
    // Format only: eleven digits. The check digit (position 2) is not checked because its
    // formula is not published.
    return CheckDigits(s, 11);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("0100101234"));
}
