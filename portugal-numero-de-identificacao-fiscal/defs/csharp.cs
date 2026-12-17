// ==== portugal-numero-de-identificacao-fiscal
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly nine (else Length).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    var d = DigitsOf(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    var check = 11 - WeightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) == d[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks ten and eleven map to zero.</summary>
[Fact]
public void ChecksTenAndElevenMapToZero()
{
    Assert.Null(Id.Validate("123456789"));
    Assert.Null(Id.Validate("200000080"));
    Assert.Null(Id.Validate("200000020"));
    Assert.Equal(E.Checksum, Id.Validate("123456780"));
}
