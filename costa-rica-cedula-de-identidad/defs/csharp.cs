// ==== costa-rica-cedula-de-identidad
private static E? ValidateCompact(string s)
{
    // Digits only (else Characters); nine digits P TTTT AAAA, or ten with a leading zero
    // (else Length).
    if (CheckDigits(s, 9, 10) is { } shape)
    {
        return shape;
    }
    // Drop the optional leading zero of the ten-digit form; a ten-digit number not starting
    // with 0 has no place for its extra digit, so it is a Structure error.
    var t = s;
    if (t.Length == 10)
    {
        if (!t.StartsWith('0'))
        {
            return E.Structure;
        }
        t = t[1..];
    }
    // The province digit (position 0) runs 1 to 9; 0 is not a province, so Structure. There
    // is no check digit to apply.
    return t.StartsWith('0') ? E.Structure : null;
}
/// <summary>
/// The dashed form P-TTTT-AAAA with each part zero-padded, or any other form with its
/// separators removed.
/// </summary>
private static string CompactUnchecked(string value)
{
    // Trim white space as Rust's str::trim does (the Unicode White_Space set), listed
    // explicitly so the set does not depend on the runtime's own white-space table.
    char[] whiteSpace =
    [
        '\t', '\n', '\v', '\f', '\r', ' ', (char)0x0085, (char)0x00A0, (char)0x1680, (char)0x2000,
        (char)0x2001, (char)0x2002, (char)0x2003, (char)0x2004, (char)0x2005, (char)0x2006,
        (char)0x2007, (char)0x2008, (char)0x2009, (char)0x200A, (char)0x2028, (char)0x2029,
        (char)0x202F, (char)0x205F, (char)0x3000,
    ];
    // Split the written form P-TTTT-AAAA on dashes to see whether it is the dashed layout.
    var parts = value.Trim(whiteSpace).Split('-');
    // Dashed layout: three all-digit parts, a one-digit province, and a volume and entry of
    // at most four digits each (the leading zeros are often omitted when written).
    if (parts.Length == 3 && IsDigits(parts[0]) && IsDigits(parts[1]) && IsDigits(parts[2])
        && parts[0].Length == 1 && parts[1].Length <= 4 && parts[2].Length <= 4)
    {
        // Zero-pad the volume and entry to four digits so 1-613-584 becomes 106130584.
        return parts[0] + parts[1].PadLeft(4, '0') + parts[2].PadLeft(4, '0');
    }
    // Any other written form: just remove separators and let ValidateCompact judge it.
    return StripSeparators(value);
}
// TESTS
/// <summary>Reads the dashed form.</summary>
[Fact]
public void ReadsTheDashedForm()
{
    // The dashed form with short parts is zero-padded to nine digits.
    Assert.Equal("106130584", Id.Compact("1-613-584"));
    // That padded form is then accepted.
    Assert.Null(Id.Validate("1-613-584"));
    // Unicode White_Space around the dashed form is trimmed; U+001C is not White_Space.
    Assert.Equal("106130584", Id.Compact("\u00a01-613-584\u3000"));
    Assert.Null(Id.Validate("\u00a01-613-584\u3000"));
    Assert.Equal(E.Characters, Id.Validate("\u001c1-613-584"));
    // The ten-digit form with a leading zero is accepted.
    Assert.Null(Id.Validate("0106130584"));
    // After the leading zero is dropped, province 0 remains, which does not exist.
    Assert.Equal(E.Structure, Id.Validate("0006130584"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("10613058"));
}
