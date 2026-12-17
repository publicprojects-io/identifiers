// ==== alba-community-health-index
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten of them (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!IsMonthDay(Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    var d = DigitsOf(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    var check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 || check != d[9])
    {
        return E.Checksum;
    }
    // Date and check digit are both valid.
    return null;
}
// TESTS
/// <summary>Rejects a wrong check digit and a bad date.</summary>
[Fact]
public void RejectsWrongCheckAndBadDate()
{
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    Assert.Equal(E.Checksum, Id.Validate("0101801239"));
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    Assert.Equal(E.Date, Id.Validate("3201801238"));
    // Nine digits is one short of the required ten.
    Assert.Equal(E.Length, Id.Validate("010101001"));
}
