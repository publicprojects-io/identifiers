// ==== hanguk-jumin-deungnok-beonho
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters), thirteen of them (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Position 6 (the first digit after the dash) encodes sex and century: 9/0 for 1800s,
    // 1/2 (citizens) and 5/6 (foreigners) for 1900s, 3/4 and 7/8 for 2000s.
    var century = s[6] switch
    {
        '9' or '0' => 1800,
        '1' or '2' or '5' or '6' => 1900,
        _ => 2000,
    };
    // Positions 0-5 are YYMMDD; with the century known, the full date (leap years included)
    // must exist, else a Date error. The legacy check digit is not applied because numbers
    // issued since October 2020 no longer satisfy it.
    return IsCalendarDate(century + Field(s[0..2]), Field(s[2..4]), Field(s[4..6])) ? null : E.Date;
}
// TESTS
/// <summary>Uses the century digit.</summary>
[Fact]
public void UsesTheCenturyDigit()
{
    // Century digit 3 means 2000, a leap year, so 29 February exists.
    Assert.Null(Id.Validate("000229-3000000"));
    // Century digit 1 means 1900, not a leap year, so 29 February does not exist.
    Assert.Equal(E.Date, Id.Validate("000229-1000000"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("800101123456"));
}
