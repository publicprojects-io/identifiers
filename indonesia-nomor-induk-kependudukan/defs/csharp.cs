// ==== indonesia-nomor-induk-kependudukan
private static E? ValidateCompact(string s)
{
    // A NIK is sixteen digits.
    if (CheckDigits(s, 16) is { } shape)
    {
        return shape;
    }
    // Digits 1-6 are the region: province (1-2), regency or city (3-4) and district (5-6).
    // No province is numbered 00, so that start is Structure.
    if (s.StartsWith("00", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // Digits 7-8 are the birth day; women have 40 added (41 to 71), so remove it first.
    var day = Field(s[6..8]);
    if (day > 40)
    {
        day -= 40;
    }
    // Digits 9-10 are the month (11-12 the two-digit year, 13-16 a sequence). The day and month
    // must be possible in some year, else Date.
    return IsMonthDay(Field(s[8..10]), day) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0071014501800001"));
}
