// ==== norge-fodselsnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    var d = DigitsOf(s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    var day = Field(s[0..2]);
    var month = Field(s[2..4]);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40)
    {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40)
    {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    var yy = Field(s[4..6]);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    var serial = Field(s[6..9]);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    int century;
    if (serial < 500)
    {
        century = 1900;
    }
    else if (serial < 750 && yy >= 54)
    {
        century = 1800;
    }
    else if (serial >= 900 && yy >= 40)
    {
        century = 1900;
    }
    else if (yy < 40)
    {
        century = 2000;
    }
    else
    {
        return E.Date;
    }
    // The resulting full date must exist, leap years included (else Date).
    if (!IsCalendarDate(century + yy, month, day))
    {
        return E.Date;
    }
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    int K(int[] weights)
    {
        var n = 11 - WeightedSum(d, weights) % 11;
        return n == 11 ? 0 : n;
    }
    // The first check digit (position 10) covers the nine date and individual digits.
    var k1 = K([3, 7, 6, 1, 8, 9, 4, 5, 2]);
    // The second check digit (position 11) covers those nine plus the first check digit.
    var k2 = K([5, 4, 3, 2, 7, 6, 5, 4, 3, 2]);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10)
    {
        return null;
    }
    return E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Date, Id.Validate("81010750160"));
    Assert.Equal(E.Checksum, Id.Validate("11010750160"));
}
