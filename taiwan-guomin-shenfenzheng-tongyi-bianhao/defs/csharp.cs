// ==== taiwan-guomin-shenfenzheng-tongyi-bianhao
private static E? ValidateCompact(string s)
{
    // Only upper-case letters and digits occur; anything else is Characters.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // One letter and nine digits: ten characters.
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Position 1 is the letter of the city or county of first registration. Position 2 is the
    // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
    // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
    if (s[0] is not (>= 'A' and <= 'Z') || s[1] is not ('1' or '2' or '8' or '9') || !IsDigits(s[1..]))
    {
        return E.Structure;
    }
    // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
    // and sit out of alphabetical order, I=34 and O=35).
    const string letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
    // The two-digit code for the first letter (its index in that order plus 10).
    var code = Math.Max(letters.IndexOf(s[0], StringComparison.Ordinal), 0) + 10;
    // The nine digits after the letter: sex digit, seven serial digits, check digit.
    var d = DigitsOf(s[1..]);
    // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
    // eight digits, and 1 to the check digit d[8].
    var sum = (code / 10) + (code % 10 * 9) + WeightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8];
    // The total must be a multiple of 10, else Checksum.
    return sum % 10 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0123456789"));
    Assert.Equal(E.Checksum, Id.Validate("B123456789"));
}
