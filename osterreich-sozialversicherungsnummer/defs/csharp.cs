// ==== osterreich-sozialversicherungsnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    var d = DigitsOf(s);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0)
    {
        return E.Structure;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!IsMonthDay(Field(s[6..8]), Field(s[4..6])))
    {
        return E.Date;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    var remainder = WeightedSum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    return remainder != 10 && remainder == d[3] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0237010180"));
}
