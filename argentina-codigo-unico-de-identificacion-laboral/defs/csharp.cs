// ==== argentina-codigo-unico-de-identificacion-laboral
private static E? ValidateCompact(string s)
{
    // A CUIL/CUIT is eleven digits: prefix (2), DNI (8), check (1).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digits 1-2 give the type: 20 male, 27 female, 23 and 24 used when the usual prefix would
    // yield a check of 10, and 30, 33, 34 for legal entities. Anything else is Structure.
    if (s[..2] is not ("20" or "23" or "24" or "27" or "30" or "33" or "34"))
    {
        return E.Structure;
    }
    var d = DigitsOf(s);
    // Modulo 11 checksum: the first ten digits times 5 4 3 2 7 6 5 4 3 2 (the ten weights stop
    // before the check digit). The check is 11 minus the remainder, with 11 written as 0.
    var n = 11 - (WeightedSum(d, [5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11);
    var check = n == 11 ? 0 : n;
    // A check of 10 cannot be written in one digit; AFIP changes the prefix to 23 instead, so a
    // 10 here means no valid number exists. Otherwise digit 11 must equal the check.
    return check != 10 && check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("2012345678"));
    Assert.Equal(E.Structure, Id.Validate("00123456786"));
    Assert.Equal(E.Checksum, Id.Validate("30123456786"));
}
