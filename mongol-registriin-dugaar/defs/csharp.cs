// ==== mongol-registriin-dugaar
private static E? ValidateCompact(string s)
{
    // The Mongolian Cyrillic upper-case alphabet: the Russian letters plus Ө and Ү.
    const string Letters = "АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ";
    static bool Letter(char c) => Letters.Contains(c);
    static bool Digit(char c) => c is >= '0' and <= '9';
    // Only ASCII digits and Mongolian Cyrillic upper-case letters may appear (an empty value
    // fails too); anything else is Characters. Every allowed character is a single UTF-16
    // unit, so a surrogate (half of any character outside the BMP) fails here too.
    if (s.Length == 0)
    {
        return E.Characters;
    }
    foreach (var c in s)
    {
        if (!(Digit(c) || Letter(c)))
        {
            return E.Characters;
        }
    }
    // Two letters and eight digits: ten characters (not bytes), else Length. After the check
    // above each character is one UTF-16 unit, so the string length counts characters.
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Characters 0-1 are letters and 2-9 digits; anything else is Structure.
    if (!(Letter(s[0]) && Letter(s[1]) && IsDigits(s[2..])))
    {
        return E.Structure;
    }
    // The eight digits, now ASCII, so positions are character positions.
    var d = s[2..];
    // A month above 20 marks a birth in 2000 or later; otherwise the 1900s.
    var month = Field(d[2..4]);
    int year;
    if (month > 20)
    {
        year = 2000 + Field(d[..2]);
        month -= 20;
    }
    else
    {
        year = 1900 + Field(d[..2]);
    }
    // The birth date must be a real day, else Date. The control digit is not checked.
    return IsCalendarDate(year, month, Field(d[4..6])) ? null : E.Date;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("УБ9001011"));
    Assert.Equal(E.Structure, Id.Validate("У190010112"));
    Assert.Equal(E.Date, Id.Validate("УБ90130112"));
    Assert.Null(Id.Validate("ӨҮ02270934"));
    Assert.Equal(E.Characters, Id.Validate("уб90010112"));
    Assert.Equal(E.Characters, Id.Validate("UB90010112"));
}
