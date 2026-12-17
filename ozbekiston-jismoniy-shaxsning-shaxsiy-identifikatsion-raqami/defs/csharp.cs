// ==== ozbekiston-jismoniy-shaxsning-shaxsiy-identifikatsion-raqami
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters), fourteen of them (else Length).
    if (CheckDigits(s, 14) is { } shape)
    {
        return shape;
    }
    // Position 0 encodes sex and century (1-2 for the 1800s, 3-4 the 1900s, 5-6 the 2000s);
    // other values are a Structure error. No check digit is applied because none is published.
    return s[0] is >= '1' and <= '6' ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("3123456789012"));
    Assert.Equal(E.Structure, Id.Validate("01234567890123"));
}
