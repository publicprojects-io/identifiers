// ==== lietuva-asmens-kodas
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var d = DigitsOf(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (d[0] is < 1 or > 6)
    {
        return E.Structure;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    var century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[1..3]), Field(s[3..5]), Field(s[5..7])))
    {
        return E.Date;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    var check = WeightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10)
    {
        check = WeightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check == 10)
        {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("03309240064"));
    Assert.Equal(E.Date, Id.Validate("33319240064"));
    Assert.Equal(E.Checksum, Id.Validate("13309240064"));
}
