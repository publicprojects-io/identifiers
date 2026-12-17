// ==== slovensko-rodne-cislo
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    if (CheckDigits(s, 9, 10) is { } shape)
    {
        return shape;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    var yy = Field(s[0..2]);
    var month = Field(s[2..4]);
    var day = Field(s[4..6]);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (s.Length == 9 && yy >= 54)
    {
        return E.Structure;
    }
    // Women have 50 added to the month; remove it.
    if (month > 50)
    {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20)
    {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    var year = s.Length == 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!IsCalendarDate(year, month, day))
    {
        return E.Date;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.Length == 9)
    {
        return null;
    }
    // Positions 1-9 and the check digit in position 10.
    var first9 = Number(s[..9]);
    var check = Number(s[9..]);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (Number(s) % 11 == 0 || (first9 % 11 == 10 && check == 0))
    {
        return null;
    }
    return E.Checksum;
}
// TESTS
/// <summary>Checks nine digit overflow month and mod11.</summary>
[Fact]
public void ChecksNineDigitOverflowMonthAndMod11()
{
    Assert.Null(Id.Validate("530101/123"));
    Assert.Equal(E.Structure, Id.Validate("540101/123"));
    Assert.Null(Id.Validate("047101/0012"));
    Assert.Null(Id.Validate("800101/0040"));
    Assert.Equal(E.Date, Id.Validate("010229/0016"));
    Assert.Equal(E.Checksum, Id.Validate("736028/5164"));
}
