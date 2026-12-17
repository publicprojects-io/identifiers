// ==== south-africa-identity-number
private static E? ValidateCompact(string s)
{
    // A South African ID number is thirteen digits.
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Digits 1-6 are the birth date YYMMDD: digits 3-4 the month and 5-6 the day. The century
    // is not encoded, so 29 February is allowed in any year; an impossible day is Date.
    if (!IsMonthDay(Field(s[2..4]), Field(s[4..6])))
    {
        return E.Date;
    }
    // Digits 7-10 are a sequence number (0000-4999 female, 5000-9999 male), not checked here.
    // Digit 11 is citizenship: 0 for a citizen, 1 for a permanent resident; else Structure.
    if (s[10] is not ('0' or '1'))
    {
        return E.Structure;
    }
    // Digit 12 (historically a race marker, now usually 8) is not checked. Digit 13 is a Luhn
    // check over the whole number; failure is Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("8001015009287"));
}
