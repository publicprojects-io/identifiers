// ==== france-numero-d-identification-au-repertoire
private static E? ValidateCompact(string s)
{
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (s.Length == 0)
    {
        return E.Characters;
    }
    foreach (var c in s)
    {
        if (c is not ((>= '0' and <= '9') or 'A' or 'B'))
        {
            return E.Characters;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (s.Length != 15)
    {
        return E.Length;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    var department = s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!IsDigits(s[..5])
        || !(IsDigits(department) || department == "2A" || department == "2B")
        || !IsDigits(s[7..]))
    {
        return E.Structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    var body = s[..13]
        .Replace("2A", "19", StringComparison.Ordinal)
        .Replace("2B", "18", StringComparison.Ordinal);
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - Modulo(body, 97) == Number(s[13..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("A55081416802538"));
    Assert.Equal(E.Checksum, Id.Validate("055081416802538"));
}
