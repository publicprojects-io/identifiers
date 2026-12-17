// ==== polska-numer-identyfikacji-podatkowej
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    var d = DigitsOf(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    var remainder = WeightedSum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder != 10 && remainder == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("0234563218"));
}
