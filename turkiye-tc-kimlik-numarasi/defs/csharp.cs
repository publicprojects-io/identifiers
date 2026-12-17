// ==== turkiye-tc-kimlik-numarasi
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Numbers are never issued with a leading zero (Structure).
    if (s.StartsWith('0'))
    {
        return E.Structure;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    var d = DigitsOf(s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    var odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    var even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The Euclidean remainder keeps the result in 0..10 even when the difference is negative.
    if ((((odd * 7 - even) % 10) + 10) % 10 != d[9])
    {
        return E.Checksum;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    var sum = 0;
    for (var i = 0; i < 10; i++)
    {
        sum += d[i];
    }
    return sum % 10 == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("00000000146"));
    Assert.Equal(E.Checksum, Id.Validate("20000000146"));
}
