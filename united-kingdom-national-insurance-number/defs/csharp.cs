// ==== united-kingdom-national-insurance-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.Length != 9)
    {
        return E.Length;
    }
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    static bool FirstOk(char c) => c is >= 'A' and <= 'Z' && !"DFIQUV".Contains(c, StringComparison.Ordinal);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    var shape = FirstOk(s[0])
        && FirstOk(s[1])
        && s[1] != 'O'
        && IsDigits(s[2..8])
        && s[8] is >= 'A' and <= 'D';
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || s[..2] is "BG" or "GB" or "KN" or "NK" or "NT" or "TN" or "ZZ")
    {
        return E.Structure;
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
/// <summary>Covers prose example.</summary>
[Fact]
public void CoversProseExample()
{
    Assert.Null(Id.Validate("AB123456A"));
}
