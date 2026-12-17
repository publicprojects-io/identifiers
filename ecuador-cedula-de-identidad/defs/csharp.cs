// ==== ecuador-cedula-de-identidad
private static E? ValidateCompact(string s)
{
    // A cédula is exactly ten digits.
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    var d = DigitsOf(s);
    // Digits 1-2 are the province of registration: 01 to 24 for the provinces, 30 for
    // Ecuadorians registered abroad.
    var province = Field(s[..2]);
    // Digit 3 is below 6 for natural persons (6 and 9 belong to public and private entities in
    // the RUC numbering). A bad province or third digit is reported as Structure.
    if (!((province >= 1 && province <= 24) || province == 30) || d[2] > 5)
    {
        return E.Structure;
    }
    // Modulo 10 checksum over the first nine digits with weights 2 1 2 1 ... from the left.
    // A two-digit product has 9 subtracted, which equals adding its two digits (as in Luhn).
    var sum = 0;
    for (var i = 0; i < 9; i++)
    {
        // Even positions (first, third, ...) are doubled; odd positions are kept.
        var product = d[i] * (i % 2 == 0 ? 2 : 1);
        // Reduce a product of 10 to 18 to its digit sum.
        sum += product > 9 ? product - 9 : product;
    }
    // The tenth digit brings the sum up to the next multiple of 10 (0 when already there).
    return (10 - (sum % 10)) % 10 == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks province abroad and person digit.</summary>
[Fact]
public void ChecksProvinceAbroadAndPersonDigit()
{
    Assert.Null(Id.Validate("1710034065"));
    Assert.Null(Id.Validate("3010034068"));
    Assert.Equal(E.Structure, Id.Validate("2510034065"));
    Assert.Equal(E.Structure, Id.Validate("1760034065"));
    Assert.Equal(E.Checksum, Id.Validate("1710034066"));
}
