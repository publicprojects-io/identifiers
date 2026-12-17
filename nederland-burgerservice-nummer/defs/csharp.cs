// ==== nederland-burgerservice-nummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly nine (else Length).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Signed digit values, because the last digit has a negative weight.
    var d = DigitsOf(s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    var sum = WeightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1]);
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return sum % 11 == 0 && sum != 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks elfproef and rejects all zeros.</summary>
[Fact]
public void ChecksElfproefAndRejectsAllZeros()
{
    Assert.Null(Id.Validate("111222333"));
    Assert.Equal(E.Checksum, Id.Validate("000000000"));
    Assert.Equal(E.Checksum, Id.Validate("111222334"));
}
