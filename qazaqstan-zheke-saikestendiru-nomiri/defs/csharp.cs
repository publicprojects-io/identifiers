// ==== qazaqstan-zheke-saikestendiru-nomiri
private static E? ValidateCompact(string s)
{
    // An IIN is twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // Digit 7 encodes century and sex (odd male, even female); only 1 to 6 exist, else Structure.
    if (d[6] < 1 || d[6] > 6)
    {
        return E.Structure;
    }
    // Map 1-2 to 1800, 3-4 to 1900 and 5-6 to 2000.
    var century = 1800 + ((d[6] - 1) / 2 * 100);
    // Digits 1-6 are YYMMDD (1-2 year, 3-4 month, 5-6 day). With the century known the full
    // date, leap years included, can be checked; an impossible date is Date.
    if (!IsCalendarDate(century + Field(s[..2]), Field(s[2..4]), Field(s[4..6])))
    {
        return E.Date;
    }
    // First pass: the first eleven digits weighted 1 to 11, modulo 11.
    var check = WeightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]) % 11;
    // A result of 10 does not fit one digit, so a second pass uses the weights shifted by two
    // (3 to 11, then 1, 2).
    if (check == 10)
    {
        check = WeightedSum(d, [3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2]) % 11;
    }
    // If the second pass also gives 10 the number is never issued; otherwise digit 12 must equal
    // the check. Either failure is Checksum.
    return check != 10 && check == d[11] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("050101300016"));
}
