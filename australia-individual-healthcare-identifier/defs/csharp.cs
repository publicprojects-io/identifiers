// ==== australia-individual-healthcare-identifier
private static E? ValidateCompact(string s)
{
    // An IHI is sixteen digits, in the same format as a card number.
    if (CheckDigits(s, 16) is { } shape)
    {
        return shape;
    }
    // 80036 is the Australian healthcare issuer prefix and the following 0 marks an
    // individual (providers and organisations use 1 and 2); any other start is Structure.
    if (!s.StartsWith("800360", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // The sixteenth digit is a Luhn check over the whole number; failure is Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("800360876543210"));
    Assert.Equal(E.Structure, Id.Validate("0003608765432109"));
    Assert.Equal(E.Checksum, Id.Validate("8003600765432109"));
}
