// ==== malaysia-kad-pengenalan
private static E? ValidateCompact(string s)
{
    // A MyKad number is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // Digits 3-4 are the birth month and 5-6 the day (1-2 the year, century unknown, so 29
    // February is accepted in any year). Digits 7-8 (place of birth) and 9-12 (serial, last
    // digit odd for men) are not checked. An impossible date is Date.
    return IsMonthDay(Field(s[2..4]), Field(s[4..6])) ? null : E.Date;
}
// TESTS
/// <summary>Checks month day and leap day.</summary>
[Fact]
public void ChecksMonthDayAndLeapDay()
{
    Assert.Null(Id.Validate("800101-14-5678"));
    Assert.Null(Id.Validate("990229-14-5678"));
    Assert.Equal(E.Date, Id.Validate("800230-14-5678"));
}
