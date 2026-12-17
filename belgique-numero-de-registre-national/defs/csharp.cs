// ==== belgique-numero-de-registre-national
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    var month = Field(s[2..4]);
    var day = Field(s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 && month is not (>= 20 and <= 32) && month is not (>= 40 and <= 52))
    {
        return E.Date;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31)
    {
        return E.Date;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (Field(s[6..9]) == 0)
    {
        return E.Structure;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    var check = Number(s[9..]);
    var number = Number(s[..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    static long Expected(long n) => 97 - (n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == Expected(number) || check == Expected(2_000_000_000 + number))
    {
        return null;
    }
    return E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Null(Id.Validate("20.01.01-001.37"));
}

/// <summary>Checks century bis months and serial.</summary>
[Fact]
public void ChecksCenturyBisMonthsAndSerial()
{
    Assert.Null(Id.Validate("00.01.01-001.05"));
    Assert.Null(Id.Validate("85.27.30-033.71"));
    Assert.Null(Id.Validate("85.47.30-033.17"));
    Assert.Null(Id.Validate("85.00.00-001.38"));
    Assert.Equal(E.Date, Id.Validate("85.13.01-001.00"));
    Assert.Equal(E.Structure, Id.Validate("85.07.30-000.61"));
    Assert.Equal(E.Checksum, Id.Validate("85.07.30-033.29"));
}
