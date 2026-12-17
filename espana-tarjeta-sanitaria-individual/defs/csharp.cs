// ==== espana-tarjeta-sanitaria-individual
private static E? ValidateCompact(string s)
{
    // Regional layouts differ, so only the character set is common: digits and upper-case
    // letters, else a Characters error.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Length bounds cover the shortest regional code up to the 16-character CIP-SNS. No check
    // digit is applied because no common one is published.
    return s.Length is >= 8 and <= 16 ? null : E.Length;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("00000000000000000000"));
}
