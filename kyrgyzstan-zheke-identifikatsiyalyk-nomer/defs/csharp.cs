// ==== kyrgyzstan-zheke-identifikatsiyalyk-nomer
private static E? ValidateCompact(string s)
{
    // A personal identification number (PIN) is fourteen digits.
    if (CheckDigits(s, 14) is { } shape)
    {
        return shape;
    }
    // The first digit is the sex: 1 female, 2 male. Anything else (0 marks a legal entity) is
    // Structure.
    if (s[0] is not ('1' or '2'))
    {
        return E.Structure;
    }
    // Digits 1-8 are DDMMYYYY with a four-digit year; an impossible date is Date. The check
    // digit is not checked because its algorithm is not published.
    return IsCalendarDate(Field(s[5..9]), Field(s[3..5]), Field(s[1..3])) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("2150119901001"));
    Assert.Equal(E.Structure, Id.Validate("01501199010012"));
    Assert.Equal(E.Date, Id.Validate("23002199010012"));
    Assert.Null(Id.Validate("12902200050011"));
}
