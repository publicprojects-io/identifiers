// ==== guatemala-codigo-unico-de-identificacion
private static E? ValidateCompact(string s)
{
    // Number of municipalities in each of the 22 departments, indexed by department code
    // minus one (01 Guatemala has 17, 02 El Progreso 8, ..., 22 Jutiapa 17).
    int[] municipalities = [17, 8, 16, 16, 13, 14, 19, 8, 24, 21, 9, 30, 32, 21, 8, 17, 14, 5, 11, 11, 7, 17];
    // Digits only (else Characters), thirteen of them (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Positions 9-10 are the department and 11-12 the municipality within it. Positions 0-7
    // (sequence) are free and position 8 (check digit) is not verified: RENAP keeps it secret.
    var department = Field(s[9..11]);
    var municipality = Field(s[11..13]);
    // Look up the municipality count for the department; department 00 underflows and codes
    // above 22 fall off the table, both reported as Structure.
    if (department < 1 || department > municipalities.Length)
    {
        return E.Structure;
    }
    var count = municipalities[department - 1];
    // The municipality must be 01 up to that department's count, else Structure.
    return municipality >= 1 && municipality <= count ? null : E.Structure;
}
// TESTS
/// <summary>Checks department and municipality.</summary>
[Fact]
public void ChecksDepartmentAndMunicipality()
{
    // Department 23 does not exist.
    Assert.Equal(E.Structure, Id.Validate("2643138602301"));
    // Department 01 has only 17 municipalities, so 18 is out of range.
    Assert.Equal(E.Structure, Id.Validate("2643138600118"));
    // Municipality 17, the last one in department 01, is accepted.
    Assert.Null(Id.Validate("2643138600117"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("264313860010"));
}
