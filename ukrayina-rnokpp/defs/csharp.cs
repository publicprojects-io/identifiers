// ==== ukrayina-reyestratsiyniy-nomer-oblikovoyi-kartky-platnyka-podatkiv
private static E? ValidateCompact(string s)
{
    // The individual taxpayer number (RNOKPP) is ten digits; the first five count days since
    // 31 December 1899 (the birth date), but that is not checked here.
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // C# integers are signed, so the negative first weight needs no special type.
    var d = DigitsOf(s);
    // The first nine digits weighted -1 5 7 9 4 6 10 5 7 (the sum stops after nine weights).
    var sum = WeightedSum(d, [-1, 5, 7, 9, 4, 6, 10, 5, 7]);
    // A Euclidean remainder keeps the result in 0 to 10 even for a negative sum; then modulo 10
    // turns 10 into 0. The result must equal the tenth digit, else Checksum.
    return (((sum % 11) + 11) % 11) % 10 == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("300632185"));
    Assert.Equal(E.Checksum, Id.Validate("0006321856"));
}
