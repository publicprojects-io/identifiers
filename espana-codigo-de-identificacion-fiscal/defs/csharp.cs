// ==== espana-codigo-de-identificacion-fiscal
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (s.Length != 9)
    {
        return E.Length;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!IsDigits(s[..8]) || s[8] is < 'A' or > 'Z')
    {
        return E.Structure;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    const string table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23).
    var index = (int)(Number(s[..8]) % 23);
    // Position 9 must be that letter; otherwise Checksum.
    return table[index] == s[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Null(Id.Validate("99111222J"));
    Assert.Equal(E.Checksum, Id.Validate("99111222M"));
}
