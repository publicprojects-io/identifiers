// ==== singapore-national-registration-identity-card
private static E? ValidateCompact(string s)
{
    // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Prefix letter, seven digits and check letter: nine characters.
    if (s.Length != 9)
    {
        return E.Length;
    }
    // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
    // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
    // position 9 is a letter. Characters in the wrong places are Structure.
    if (s[0] is not ('S' or 'T' or 'F' or 'G') || !IsDigits(s[1..8]) || s[8] is not (>= 'A' and <= 'Z'))
    {
        return E.Structure;
    }
    // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
    // from the 1900s series (S and F) for the same seven digits.
    var offset = s[0] is 'T' or 'G' ? 4 : 0;
    // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
    var sum = WeightedSum(DigitsOf(s[1..8]), [2, 7, 6, 5, 4, 3, 2]) + offset;
    // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
    // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
    var table = s[0] is 'S' or 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
    // The looked-up letter must equal the ninth character, else Checksum.
    return table[sum % 11] == s[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("S1234567"));
    Assert.Equal(E.Structure, Id.Validate("01234567D"));
    Assert.Equal(E.Checksum, Id.Validate("F1234567D"));
}
