// ==== sverige-personnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), ten or twelve of them (else Length).
    if (CheckDigits(s, 10, 12) is { } shape)
    {
        return shape;
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    var ten = s.Length == 12 ? s[2..] : s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    var mm = Field(ten[2..4]);
    var dd = Field(ten[4..6]);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60)
    {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    var dateOk = s.Length == 12
        ? IsCalendarDate(Field(s[0..4]), mm, dd)
        : mm is >= 1 and <= 12 && dd is >= 1 and <= 31;
    // An impossible date is reported as Date.
    if (!dateOk)
    {
        return E.Date;
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return LuhnValid(ten) ? null : E.Checksum;
}
/// <summary>Separators and "+" removed; see <see cref="Compact"/>.</summary>
private static string CompactUnchecked(string value)
{
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return StripSeparators(value).Replace("+", string.Empty, StringComparison.Ordinal);
}
// TESTS
/// <summary>Checks plus coordination and leap years.</summary>
[Fact]
public void ChecksPlusCoordinationAndLeapYears()
{
    Assert.Null(Id.Validate("811218+9876"));
    Assert.Null(Id.Validate("811278-9873"));
    Assert.Null(Id.Validate("20000229-2399"));
    Assert.Equal(E.Date, Id.Validate("19000229-2399"));
    Assert.Equal(E.Checksum, Id.Validate("19811218-9877"));
}
