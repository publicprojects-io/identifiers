// ==== bharat-aadhaar
private static E? ValidateCompact(string s)
{
    // An Aadhaar number is always twelve digits.
    if (CheckDigits(s, 12) is { } shape)
    {
        return shape;
    }
    // UIDAI issues numbers whose first digit is 2 to 9; a number starting 0 or 1 is never
    // issued, so it is reported as Structure.
    if (s.StartsWith('0') || s.StartsWith('1'))
    {
        return E.Structure;
    }
    // The twelfth digit is a Verhoeff check digit, which catches every single-digit error and
    // every swap of adjacent digits. A failure is reported as Checksum.
    return VerhoeffValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Rejects a leading one and a wrong check.</summary>
[Fact]
public void RejectsALeadingOneAndAWrongCheck()
{
    // A leading 1 is never issued, so the structure rule fires before the checksum is computed.
    Assert.Equal(E.Structure, Id.Validate("1341 2341 2346"));
    // The example number with its last digit changed fails the Verhoeff check.
    Assert.Equal(E.Checksum, Id.Validate("2341 2341 2345"));
}
