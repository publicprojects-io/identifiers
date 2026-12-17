// ==== united-states-social-security-number
private static E? ValidateCompact(string s)
{
    // An SSN is nine digits.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Digits 1-3 are the area number.
    var area = Field(s[..3]);
    // The SSA never issues area 000 or 666, and 900-999 is reserved (used by ITINs). Digits 4-5
    // (the group) cannot be 00 and digits 6-9 (the serial) cannot be 0000. Any of these is
    // Structure; there is no checksum, so nothing else can be verified.
    if (area == 0 || area == 666 || area >= 900 || s[3..5] == "00" || s[5..] == "0000")
    {
        return E.Structure;
    }
    return null;
}
// TESTS
/// <summary>Checks excluded area group and serial.</summary>
[Fact]
public void ChecksExcludedAreaGroupAndSerial()
{
    Assert.Null(Id.Validate("123-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("000-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("666-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("900-45-6789"));
    Assert.Equal(E.Structure, Id.Validate("123-00-6789"));
    Assert.Equal(E.Structure, Id.Validate("123-45-0000"));
}
