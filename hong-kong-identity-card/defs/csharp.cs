// ==== hong-kong-identity-card
private static E? ValidateCompact(string s)
{
    // Only upper-case letters and digits remain once separators and brackets are removed.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The number of leading letters: one for most cards, two for some later series.
    var letters = 0;
    while (letters < s.Length && s[letters] is >= 'A' and <= 'Z')
    {
        letters++;
    }
    // The layout: one or two letters, then six digits, then the check character (a digit or
    // A for the value 10), so the total length is the letter count plus seven.
    var shape = letters >= 1
        && letters <= 2
        && s.Length == letters + 7
        && IsDigits(s[letters..(letters + 6)])
        && s[^1] is (>= '0' and <= '9') or 'A';
    // At a valid length (8 or 9) a bad layout is Structure; at any other length it is Length.
    if (!shape)
    {
        return s.Length is >= 8 and <= 9 ? E.Structure : E.Length;
    }
    // Letter values: A is 10 through Z at 35.
    static int Letter(char c) => c - 'A' + 10;
    // The checksum always uses two letter slots. With one letter the empty first slot counts
    // as a space, value 36; with two letters both are converted. s[letters - 1] is the last
    // letter.
    var values = new int[8];
    values[0] = letters == 1 ? 36 : Letter(s[0]);
    values[1] = Letter(s[letters - 1]);
    // Then the six digits, giving eight values in all.
    DigitsOf(s[letters..(letters + 6)]).CopyTo(values, 2);
    // The eight values are weighted 9 down to 2 from the left.
    var sum = WeightedSum(values, [9, 8, 7, 6, 5, 4, 3, 2]);
    // The check is 11 minus the remainder: 11 (remainder 0) is written 0, 10 is written A, and
    // 1 to 9 are written as that digit.
    var n = 11 - (sum % 11);
    var expected = n switch
    {
        11 => '0',
        10 => 'A',
        _ => (char)('0' + n),
    };
    // The computed character must equal the last character, else Checksum.
    return expected == s[^1] ? null : E.Checksum;
}
private static string CompactUnchecked(string value)
{
    // Remove the usual separators, then the brackets printed around the check digit, so
    // "A123456(3)" becomes "A1234563".
    return StripSeparators(value)
        .Replace("(", string.Empty, StringComparison.Ordinal)
        .Replace(")", string.Empty, StringComparison.Ordinal);
}
// TESTS
/// <summary>Checks one and two letter prefixes.</summary>
[Fact]
public void ChecksOneAndTwoLetterPrefixes()
{
    Assert.Null(Id.Validate("A123456(3)"));
    Assert.Null(Id.Validate("AB123402(A)"));
    Assert.Null(Id.Validate("A123404(0)"));
    Assert.Equal(E.Structure, Id.Validate("ABC12345(6)"));
    Assert.Equal(E.Structure, Id.Validate("A123456(B)"));
    Assert.Equal(E.Checksum, Id.Validate("A123456(4)"));
}
