// ==== pilipinas-philsys-card-number
private static E? ValidateCompact(string s)
{
    // Format only: sixteen digits. No check digit is applied because none is published.
    return CheckDigits(s, 16);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("123456789012"));
}
