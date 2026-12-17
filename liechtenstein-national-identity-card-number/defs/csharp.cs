// ==== liechtenstein-national-identity-card-number
private static E? ValidateCompact(string s)
{
    // Try the documented 2+8 layout first, then the 2+9 layout seen in the official example.
    // The error reported is the one from the 2+9 attempt. No check digit is published.
    return LettersThenDigits(s, 2, 8) is null ? null : LettersThenDigits(s, 2, 9);
}
/// <summary>
/// Checks that <paramref name="s"/> is exactly <paramref name="letters"/> upper-case letters
/// followed by <paramref name="digits"/> digits: a non-alphanumeric or lower-case character is
/// <c>Characters</c>, the wrong total length is <c>Length</c>, and letters and digits in the
/// wrong places are <c>Structure</c>.
/// </summary>
private static E? LettersThenDigits(string s, int letters, int digits)
{
    // Reject anything outside digits and upper-case letters first.
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // The total length is fixed by the layout.
    if (s.Length != letters + digits)
    {
        return E.Length;
    }
    // The prefix must be all letters and the rest all digits.
    return IsUpper(s[..letters]) && IsDigits(s[letters..]) ? null : E.Structure;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("ID0221435860"));
    Assert.Equal(E.Structure, Id.Validate("0D022143586"));
}
