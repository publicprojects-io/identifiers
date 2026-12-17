// ==== malta-passport-number
private static E? ValidateCompact(string s)
{
    // Format only: seven digits. No check digit is applied because none is published.
    return CheckDigits(s, 7);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123456"));
}
