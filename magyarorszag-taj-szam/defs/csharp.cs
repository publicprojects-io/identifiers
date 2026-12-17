// ==== magyarorszag-taj-szam
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly nine (else Length).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    var d = DigitsOf(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    return WeightedSum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks alternating three seven weights.</summary>
[Fact]
public void ChecksAlternatingThreeSevenWeights()
{
    Assert.Null(Id.Validate("111 111 110"));
    Assert.Null(Id.Validate("123 456 788"));
    Assert.Equal(E.Checksum, Id.Validate("111 111 111"));
}
