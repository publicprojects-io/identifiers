// ==== iran-kod-e-melli
private static E? ValidateCompact(string s)
{
    // A national code is ten digits (the first three identify the issuing office).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Codes such as 0000000000 or 1111111111 satisfy the checksum but are never issued and are
    // common placeholder input, so ten identical digits are rejected as Structure.
    var same = true;
    foreach (var c in s)
    {
        same &= c == s[0];
    }
    if (same)
    {
        return E.Structure;
    }
    var d = DigitsOf(s);
    // The first nine digits are weighted 10 down to 2 from the left; take the sum modulo 11.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // A remainder of 0 or 1 is itself the check digit; otherwise the check is 11 minus it.
    var check = remainder < 2 ? remainder : 11 - remainder;
    // The tenth digit must equal the computed check, else Checksum.
    return check == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks repeated digits and low remainders.</summary>
[Fact]
public void ChecksRepeatedDigitsAndLowRemainders()
{
    Assert.Null(Id.Validate("0499370899"));
    Assert.Null(Id.Validate("0499370090"));
    Assert.Null(Id.Validate("0499370041"));
    Assert.Equal(E.Structure, Id.Validate("1111111111"));
    Assert.Equal(E.Checksum, Id.Validate("0499370890"));
}
