// ==== schweiz-ahv-nummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!s.StartsWith("756", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    var d = DigitsOf(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    var sum = 0;
    for (var i = 0; i < 12; i++)
    {
        sum += d[i] * (i % 2 == 0 ? 1 : 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - sum % 10) % 10 == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks country prefix and ean13.</summary>
[Fact]
public void ChecksCountryPrefixAndEan13()
{
    Assert.Null(Id.Validate("756.9217.0706.00"));
    Assert.Equal(E.Structure, Id.Validate("755.9217.0769.85"));
    Assert.Equal(E.Checksum, Id.Validate("756.9217.0769.84"));
}
