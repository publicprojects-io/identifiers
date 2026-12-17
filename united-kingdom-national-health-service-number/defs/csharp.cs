// ==== united-kingdom-national-health-service-number
private static E? ValidateCompact(string s)
{
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    var d = DigitsOf(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    var check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if (check == 10 || check != d[9])
    {
        return E.Checksum;
    }
    // All rules passed.
    return null;
}
// TESTS
/// <summary>Checks modulus11 and unissued ten.</summary>
[Fact]
public void ChecksModulus11AndUnissuedTen()
{
    Assert.Null(Id.Validate("9434765080"));
    Assert.Equal(E.Checksum, Id.Validate("9434765030"));
    Assert.Equal(E.Checksum, Id.Validate("9434765918"));
}
