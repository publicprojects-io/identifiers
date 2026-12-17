// ==== italia-codice-fiscale
private static E? ValidateCompact(string s)
{
    // Omocodia: when two people would get the same code, digits are replaced (from the right)
    // by these letters, L standing for 0, M for 1, ... V for 9.
    const string omocodia = "LMNPQRSTUV";
    // Month letters: A January, B February, C March, D April, E May, H June, L July,
    // M August, P September, R October, S November, T December.
    const string months = "ABCDEHLMPRST";
    // Values for characters in odd positions (1st, 3rd, ... 15th), indexed by the character's
    // value: 0-9 for the digits 0-9, and 0-25 for the letters A-Z (so the digit 0 and the
    // letter A share the value 1, the digit 1 and B the value 0, and so on). The table is
    // fixed by the decree that defines the code. Even positions use the plain value.
    int[] odd =
    [
        1, 0, 5, 7, 9, 13, 15, 17, 19, 21, 2, 4, 18, 20, 11, 3, 6, 8, 12, 14, 16, 10, 22, 25, 24, 23,
    ];
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Always sixteen characters (else Length).
    if (s.Length != 16)
    {
        return E.Length;
    }
    // A "numeric" position holds a digit or, after omocodia, its replacement letter.
    static bool Numeric(char c) => c is >= '0' and <= '9' || omocodia.Contains(c, StringComparison.Ordinal);
    static bool Upper(char c) => c is >= 'A' and <= 'Z';
    // Layout: positions 1-3 surname letters, 4-6 name letters, 7-8 year, 9 month letter,
    // 10-11 day, 12 the letter of the place code, 13-15 its digits, 16 the check letter.
    // A letter where a number belongs, or vice versa, is a Structure error.
    var shape = IsUpper(s[..6])
        && Numeric(s[6])
        && Numeric(s[7])
        && Upper(s[8])
        && Numeric(s[9])
        && Numeric(s[10])
        && Upper(s[11])
        && Numeric(s[12])
        && Numeric(s[13])
        && Numeric(s[14])
        && Upper(s[15]);
    if (!shape)
    {
        return E.Structure;
    }
    // Read a numeric position back as its digit, undoing any omocodia replacement.
    static int Digit(char c)
    {
        var i = omocodia.IndexOf(c, StringComparison.Ordinal);
        return i >= 0 ? i : c - '0';
    }
    // Position 9 must be one of the twelve month letters; any other letter is Date.
    var month = months.IndexOf(s[8], StringComparison.Ordinal);
    if (month < 0)
    {
        return E.Date;
    }
    // Positions 10-11 are the day of birth.
    var day = Digit(s[9]) * 10 + Digit(s[10]);
    // Women have 40 added to the day (41-71); remove it to get the real day.
    if (day > 40)
    {
        day -= 40;
    }
    // The year in positions 7-8 has no century, so the month (index + 1) and day only need
    // to exist in some year, 29 February included (else Date).
    if (!IsMonthDay(month + 1, day))
    {
        return E.Date;
    }
    // Check character: sum the first fifteen characters, odd positions (index 0, 2, ...)
    // through the odd table and even positions (index 1, 3, ...) at their plain value. The
    // check is computed on the characters as written, omocodia letters included.
    var sum = 0;
    for (var i = 0; i < 15; i++)
    {
        var c = s[i];
        // A digit's value is 0-9, a letter's is its place in the alphabet from 0 (A).
        var value = c is >= '0' and <= '9' ? c - '0' : c - 'A';
        sum += i % 2 == 0 ? odd[value] : value;
    }
    // The sum modulo 26 names the check letter (0 is A, 25 is Z); position 16 must be it.
    return s[15] - 'A' == sum % 26 ? null : E.Checksum;
}
/// <summary>Spaces removed; see <see cref="Compact"/>.</summary>
private static string CompactUnchecked(string value)
{
    // Only spaces are removed; letters are not re-cased, so lower case is reported later.
    return value.Replace(" ", string.Empty, StringComparison.Ordinal);
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Null(Id.Validate("RSSMRA62B25E205I"));
    Assert.Equal(E.Checksum, Id.Validate("RSSMRA62B25E205Y"));
}

/// <summary>Checks female day and omocodia.</summary>
[Fact]
public void ChecksFemaleDayAndOmocodia()
{
    Assert.Null(Id.Validate("RSSMRA85T50A562W"));
    Assert.Null(Id.Validate("RSSMRA85T10A56NH"));
    Assert.Equal(E.Date, Id.Validate("RSSMRA85G10A562S"));
    Assert.Equal(E.Date, Id.Validate("RSSMRA85B70A562S"));
    Assert.Equal(E.Structure, Id.Validate("RSSMRA85T101562S"));
}
