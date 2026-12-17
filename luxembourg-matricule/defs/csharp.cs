// ==== luxembourg-matricule
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!IsCalendarDate(Field(s[0..4]), Field(s[4..6]), Field(s[6..8])))
    {
        return E.Date;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    var luhn = LuhnValid(s[..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    var verhoeff = VerhoeffValid(string.Concat(s[..11], s[12..]));
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? null : E.Checksum;
}
// TESTS
/// <summary>Rejects each check digit.</summary>
[Fact]
public void RejectsEachCheckDigit()
{
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    Assert.Equal(E.Checksum, Id.Validate("1893120105742"));
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    Assert.Equal(E.Checksum, Id.Validate("1893120105733"));
    // Month 13 does not exist, so the date rule fires before either check digit.
    Assert.Equal(E.Date, Id.Validate("1893130105732"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("189312010573"));
}
