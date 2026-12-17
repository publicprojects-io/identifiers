// ==== latvija-personas-kods
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (s.StartsWith("32", StringComparison.Ordinal))
    {
        return null;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    var d = DigitsOf(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2)
    {
        return E.Structure;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    var century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[4..6]), Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    var sum = WeightedSum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2]);
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the Euclidean remainder is
    // just safe.
    var check = (((1101 - sum) % 11) + 11) % 11 % 10;
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks modern prefix and legacy century.</summary>
[Fact]
public void ChecksModernPrefixAndLegacyCentury()
{
    Assert.Null(Id.Validate("32009999999"));
    Assert.Null(Id.Validate("290200-20017"));
    Assert.Equal(E.Date, Id.Validate("290200-00017"));
    Assert.Equal(E.Structure, Id.Validate("161175-39997"));
    Assert.Equal(E.Checksum, Id.Validate("161175-19998"));
}
