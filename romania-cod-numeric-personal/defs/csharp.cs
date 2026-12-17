// ==== romania-cod-numeric-personal
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    var d = DigitsOf(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0)
    {
        return E.Structure;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    var county = Field(s[7..9]);
    if (!(county is >= 1 and <= 46 || county == 51 || county == 52))
    {
        return E.Structure;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    var month = Field(s[3..5]);
    var day = Field(s[5..7]);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    int? century = d[0] switch
    {
        1 or 2 => 1900,
        3 or 4 => 1800,
        5 or 6 => 2000,
        _ => null,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    var dateOk = century is { } c
        ? IsCalendarDate(c + Field(s[1..3]), month, day)
        : IsMonthDay(month, day);
    // An impossible date is reported as Date.
    if (!dateOk)
    {
        return E.Date;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    var remainder = WeightedSum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder == 10 ? 1 : remainder) == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks counties foreigners and remainder ten.</summary>
[Fact]
public void ChecksCountiesForeignersAndRemainderTen()
{
    Assert.Null(Id.Validate("5000229510010"));
    Assert.Null(Id.Validate("7990229010012"));
    Assert.Null(Id.Validate("1800101010041"));
    Assert.Equal(E.Structure, Id.Validate("0800101221144"));
    Assert.Equal(E.Structure, Id.Validate("1800101471144"));
    Assert.Equal(E.Date, Id.Validate("3000229010010"));
    Assert.Equal(E.Checksum, Id.Validate("1800101221145"));
}
