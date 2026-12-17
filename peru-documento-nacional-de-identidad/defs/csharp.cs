// ==== peru-documento-nacional-de-identidad
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (the check character can be a letter).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Eight digits alone, or eight digits plus the check character.
    if (s.Length != 8 && s.Length != 9)
    {
        return E.Length;
    }
    // The DNI number itself (positions 0-7) must be all digits; a letter there is reported as
    // Characters because the number part allows only digits.
    if (!IsDigits(s[..8]))
    {
        return E.Characters;
    }
    // Without the optional check character there is nothing more to verify.
    if (s.Length == 8)
    {
        return null;
    }
    // r = weighted sum of the eight digits (weights 3 2 7 6 5 4 3 2) modulo 11; it indexes
    // the two equivalent check tables below.
    var r = WeightedSum(DigitsOf(s[..8]), [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    var check = s[8];
    // The check may be printed as a digit (table 65432110987) or as a letter (table
    // KJIHGFEDCBA); both encode the same value, so either match is accepted. Else Checksum.
    return "65432110987"[r] == check || "KJIHGFEDCBA"[r] == check ? null : E.Checksum;
}
// TESTS
/// <summary>Accepts with or without the check character.</summary>
[Fact]
public void AcceptsWithOrWithoutTheCheckCharacter()
{
    // The bare eight-digit number has no check to fail.
    Assert.Null(Id.Validate("10117410"));
    // The letter form of the check character is accepted (G pairs with digit 2).
    Assert.Null(Id.Validate("10117410-G"));
    // A wrong check digit is rejected.
    Assert.Equal(E.Checksum, Id.Validate("10117410-3"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("1011741020"));
}
