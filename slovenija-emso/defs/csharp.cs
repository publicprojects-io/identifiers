// ==== slovenija-emso
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    var d = DigitsOf(s);
    // Positions 5-7 are the last three digits of the year of birth.
    var yyy = Field(s[4..7]);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    var year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!IsCalendarDate(year, Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    var check = 11 - WeightedSum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if (check == 11)
    {
        check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check != 10 && check == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks millennium year and unissued ten.</summary>
[Fact]
public void ChecksMillenniumYearAndUnissuedTen()
{
    Assert.Null(Id.Validate("2902000500004"));
    Assert.Null(Id.Validate("0101006500030"));
    Assert.Equal(E.Checksum, Id.Validate("0101006500090"));
    Assert.Equal(E.Date, Id.Validate("2902900500004"));
}
