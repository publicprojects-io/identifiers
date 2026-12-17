// ==== yisrael-teudat-zehut
private static E? ValidateCompact(string s)
{
    // The full nine-digit form, including leading zeros, is required.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // A Luhn-style sum from the left: odd positions weighted 1, even positions weighted 2.
    var d = DigitsOf(s);
    var total = 0;
    for (var i = 0; i < d.Length; i++)
    {
        // Weight 1 for the first, third, ... digit and 2 for the second, fourth, ...
        var product = d[i] * (i % 2 == 0 ? 1 : 2);
        // A two-digit product (10 to 18) is replaced by the sum of its digits (minus 9).
        total += product > 9 ? product - 9 : product;
    }
    // The ninth digit is chosen so that the total is a multiple of 10; otherwise Checksum.
    return total % 10 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks nine digits and luhn.</summary>
[Fact]
public void ChecksNineDigitsAndLuhn()
{
    Assert.Null(Id.Validate("000000018"));
    Assert.Equal(E.Length, Id.Validate("18"));
    Assert.Equal(E.Checksum, Id.Validate("000000019"));
}
