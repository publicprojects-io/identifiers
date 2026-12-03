// ==== nhs-number
private static E? ValidateCompact(string s)
{
    // Only digits are allowed (else Characters), and exactly ten of them (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Work on the numeric value of each position: d[0] is the first digit, d[9] the check digit.
    var d = DigitsOf(s);
    // Multiply digits 1 to 9 by 10, 9, ..., 2 (the leftmost digit carries the highest weight)
    // and keep the remainder modulo 11; the tenth digit is not weighted.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // The check digit is 11 minus the remainder, except that 11 (remainder 0) is written as 0.
    var check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 cannot be written as one digit, so such numbers are never issued; any
    // other mismatch with the tenth digit is a typing error. Both report Checksum.
    if (check == 10 || check != d[9])
    {
        return E.Checksum;
    }
    // All rules passed.
    return null;
}
// TESTS
/// <summary>Checks modulus11 and unissued ten.</summary>
[Fact]
public void ChecksModulus11AndUnissuedTen()
{
    Assert.Null(Id.Validate("9434765080"));
    Assert.Equal(E.Checksum, Id.Validate("9434765030"));
    Assert.Equal(E.Checksum, Id.Validate("9434765918"));
}

// ==== alba-community-health-index
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten of them (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Positions 1-2 are the day and 3-4 the month of birth. The two-digit year in 5-6 has no
    // century, so only a month/day pair that exists in some year (29 February included) is
    // required; anything else is reported as Date.
    if (!IsMonthDay(Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Digit values: d[0..6] date, d[6..8] serial, d[8] sex (odd male, even female), d[9] check.
    var d = DigitsOf(s);
    // Same Modulus-11 scheme as the NHS number: weights 10 down to 2 over the first nine.
    var remainder = WeightedSum(d, [10, 9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 11 minus the remainder, with 11 written as 0.
    var check = remainder == 0 ? 0 : 11 - remainder;
    // A check of 10 is never issued; otherwise the tenth digit must match. Both are Checksum.
    if (check == 10 || check != d[9])
    {
        return E.Checksum;
    }
    // Date and check digit are both valid.
    return null;
}
// TESTS
/// <summary>Rejects a wrong check digit and a bad date.</summary>
[Fact]
public void RejectsWrongCheckAndBadDate()
{
    // The example with its check digit changed from 8 to 9 fails the Modulus-11 check.
    Assert.Equal(E.Checksum, Id.Validate("0101801239"));
    // Day 32 does not exist in any month, so the date rule fires before the checksum.
    Assert.Equal(E.Date, Id.Validate("3201801238"));
    // Nine digits is one short of the required ten.
    Assert.Equal(E.Length, Id.Validate("010101001"));
}

// ==== belgique-numero-de-registre-national
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Positions 3-4 are the month and 5-6 the day; 1-2 are the two-digit year.
    var month = Field(s[2..4]);
    var day = Field(s[4..6]);
    // Months 00-12 are ordinary (00 when the birth month is unknown). Bis numbers, issued to
    // people not in the national register, add 20 (sex unknown) or 40 (sex known) to the
    // month, giving 20-32 or 40-52. Any other month value is a Date error.
    if (month > 12 && month is not (>= 20 and <= 32) && month is not (>= 40 and <= 52))
    {
        return E.Date;
    }
    // The day may be 00 (unknown) but never above 31. The month/day pair is not checked
    // against a calendar because of these placeholder values.
    if (day > 31)
    {
        return E.Date;
    }
    // Positions 7-9 are the daily serial (odd for men, even for women); 000 is never issued,
    // which is a Structure error rather than a date or checksum problem.
    if (Field(s[6..9]) == 0)
    {
        return E.Structure;
    }
    // Positions 10-11 are the two-digit check; positions 1-9 are the number it protects.
    var check = Number(s[9..]);
    var number = Number(s[..9]);
    // The check is 97 minus the protected number modulo 97, so it runs from 01 to 97.
    static long Expected(long n) => 97 - (n % 97);
    // For births from 2000 on, a 2 is prefixed to the nine digits before the modulo, which
    // is the same as adding 2,000,000,000. The century is not written anywhere else, so the
    // number is valid if either form matches; neither matching is a Checksum error.
    if (check == Expected(number) || check == Expected(2_000_000_000 + number))
    {
        return null;
    }
    return E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Null(Id.Validate("20.01.01-001.37"));
}

/// <summary>Checks century bis months and serial.</summary>
[Fact]
public void ChecksCenturyBisMonthsAndSerial()
{
    Assert.Null(Id.Validate("00.01.01-001.05"));
    Assert.Null(Id.Validate("85.27.30-033.71"));
    Assert.Null(Id.Validate("85.47.30-033.17"));
    Assert.Null(Id.Validate("85.00.00-001.38"));
    Assert.Equal(E.Date, Id.Validate("85.13.01-001.00"));
    Assert.Equal(E.Structure, Id.Validate("85.07.30-000.61"));
    Assert.Equal(E.Checksum, Id.Validate("85.07.30-033.29"));
}

// ==== sverige-personnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), ten or twelve of them (else Length).
    if (CheckDigits(s, 10, 12) is { } shape)
    {
        return shape;
    }
    // The twelve-digit form only adds the two century digits in front, so dropping them gives
    // the standard ten-digit YYMMDDNNNC form that the rest of the checks read.
    var ten = s.Length == 12 ? s[2..] : s;
    // In the ten-digit form, positions 3-4 are the month and 5-6 the day.
    var mm = Field(ten[2..4]);
    var dd = Field(ten[4..6]);
    // A samordningsnummer (coordination number, for people not registered as residents)
    // adds 60 to the day of birth; subtract it to recover the real day.
    if (dd > 60)
    {
        dd -= 60;
    }
    // With a four-digit year the full calendar date can be checked, leap years included.
    // With only YY the century is unknown, so just the month and day ranges are checked.
    var dateOk = s.Length == 12
        ? IsCalendarDate(Field(s[0..4]), mm, dd)
        : mm is >= 1 and <= 12 && dd is >= 1 and <= 31;
    // An impossible date is reported as Date.
    if (!dateOk)
    {
        return E.Date;
    }
    // The tenth digit of the ten-digit form is a Luhn (ISO/IEC 7812) check over the whole
    // ten digits; the century digits of the long form are not part of it.
    return LuhnValid(ten) ? null : E.Checksum;
}
/// <summary>Separators and "+" removed; see <see cref="Compact"/>.</summary>
private static string CompactUnchecked(string value)
{
    // Remove the usual separators, and also "+", which in the printed form replaces "-" for
    // people aged 100 or more and so carries no information the digits need.
    return StripSeparators(value).Replace("+", string.Empty, StringComparison.Ordinal);
}
// TESTS
/// <summary>Checks plus coordination and leap years.</summary>
[Fact]
public void ChecksPlusCoordinationAndLeapYears()
{
    Assert.Null(Id.Validate("811218+9876"));
    Assert.Null(Id.Validate("811278-9873"));
    Assert.Null(Id.Validate("20000229-2399"));
    Assert.Equal(E.Date, Id.Validate("19000229-2399"));
    Assert.Equal(E.Checksum, Id.Validate("19811218-9877"));
}

// ==== polska-pesel
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..6] date, d[6..10] serial (d[9] even for women), d[10] check digit.
    var d = DigitsOf(s);
    // Positions 1-2 are the year within the century.
    var yy = Field(s[0..2]);
    // Positions 3-4 are the month plus a century offset (01-12, 21-32, 41-52, 61-72, 81-92).
    var monthField = Field(s[2..4]);
    // Positions 5-6 are the day.
    var dd = Field(s[4..6]);
    // Each block of twenty month values belongs to one century: +0 for the 1900s, +20 for the
    // 2000s, +40 for the 2100s, +60 for the 2200s, +80 for the 1800s. 100 and above cannot
    // encode any century, so it is a Date error.
    int century;
    switch (monthField / 20)
    {
        case 0:
            century = 1900;
            break;
        case 1:
            century = 2000;
            break;
        case 2:
            century = 2100;
            break;
        case 3:
            century = 2200;
            break;
        case 4:
            century = 1800;
            break;
        default:
            return E.Date;
    }
    // With the century known, the real month is the remainder and the full date must exist
    // (leap years included); otherwise Date.
    if (!IsCalendarDate(century + yy, monthField % 20, dd))
    {
        return E.Date;
    }
    // Weights 1 3 7 9 repeat over the first ten digits. The check digit is what brings the
    // weighted sum up to a multiple of 10: 10 minus the last digit of the sum, with 10 -> 0.
    var check = (10 - WeightedSum(d, [1, 3, 7, 9, 1, 3, 7, 9, 1, 3]) % 10) % 10;
    // The eleventh digit must equal it; otherwise Checksum.
    return check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks century offsets and leap years.</summary>
[Fact]
public void ChecksCenturyOffsetsAndLeapYears()
{
    Assert.Null(Id.Validate("99810100006"));
    Assert.Null(Id.Validate("00222900009"));
    Assert.Null(Id.Validate("00610100006"));
    Assert.Equal(E.Date, Id.Validate("00422900009"));
    Assert.Equal(E.Checksum, Id.Validate("44051401358"));
}

// ==== schweiz-ahv-nummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // The number is built as an EAN-13 code whose prefix 756 is the ISO 3166 numeric code for
    // Switzerland; any other prefix is not an AHV number (Structure).
    if (!s.StartsWith("756", StringComparison.Ordinal))
    {
        return E.Structure;
    }
    // Digit values: d[0..3] country prefix, d[3..12] the person's number, d[12] check digit.
    var d = DigitsOf(s);
    // EAN-13 weighting: from the left, the first twelve digits are multiplied by 1, 3, 1, 3,
    // ... (even index weight 1, odd index weight 3) and added up.
    var sum = 0;
    for (var i = 0; i < 12; i++)
    {
        sum += d[i] * (i % 2 == 0 ? 1 : 3);
    }
    // The check digit brings the sum up to the next multiple of 10 (0 if it already is one);
    // a mismatch with the thirteenth digit is Checksum.
    return (10 - sum % 10) % 10 == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks country prefix and ean13.</summary>
[Fact]
public void ChecksCountryPrefixAndEan13()
{
    Assert.Null(Id.Validate("756.9217.0706.00"));
    Assert.Equal(E.Structure, Id.Validate("755.9217.0769.85"));
    Assert.Equal(E.Checksum, Id.Validate("756.9217.0769.84"));
}

// ==== france-numero-d-identification-au-repertoire
private static E? ValidateCompact(string s)
{
    // The only letters ever used are A and B (Corsica's departments 2A and 2B); anything else,
    // including lower case, or an empty string, is a Characters error.
    if (s.Length == 0)
    {
        return E.Characters;
    }
    foreach (var c in s)
    {
        if (c is not ((>= '0' and <= '9') or 'A' or 'B'))
        {
            return E.Characters;
        }
    }
    // Thirteen-character body plus a two-digit key.
    if (s.Length != 15)
    {
        return E.Length;
    }
    // Layout: position 1 sex, 2-3 birth year, 4-5 birth month, 6-7 department of birth,
    // 8-10 commune, 11-13 order number, 14-15 key. The department is the only field that
    // may hold a letter.
    var department = s[5..7];
    // Everything before and after the department must be digits, and the department itself
    // either two digits or 2A / 2B; a letter anywhere else is a Structure error.
    if (!IsDigits(s[..5])
        || !(IsDigits(department) || department == "2A" || department == "2B")
        || !IsDigits(s[7..]))
    {
        return E.Structure;
    }
    // For the key, Corsica's 2A is read as 19 and 2B as 18 (the key was defined when the
    // whole island was department 20), turning the body into a plain 13-digit number.
    var body = s[..13]
        .Replace("2A", "19", StringComparison.Ordinal)
        .Replace("2B", "18", StringComparison.Ordinal);
    // The key (positions 14-15) is 97 minus the body modulo 97, so 01 to 97; the modulo is
    // taken digit by digit so no 13-digit arithmetic is needed. A mismatch is Checksum.
    return 97 - Modulo(body, 97) == Number(s[13..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("A55081416802538"));
    Assert.Equal(E.Checksum, Id.Validate("055081416802538"));
}

// ==== turkiye-tc-kimlik-numarasi
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Numbers are never issued with a leading zero (Structure).
    if (s.StartsWith('0'))
    {
        return E.Structure;
    }
    // Signed digit values, because the first check subtracts and can go negative.
    var d = DigitsOf(s);
    // Sum of the digits in odd positions 1, 3, 5, 7, 9 (indexes 0, 2, 4, 6, 8).
    var odd = d[0] + d[2] + d[4] + d[6] + d[8];
    // Sum of the digits in even positions 2, 4, 6, 8 (indexes 1, 3, 5, 7).
    var even = d[1] + d[3] + d[5] + d[7];
    // First check digit (position 10): 7 times the odd sum minus the even sum, modulo 10.
    // The Euclidean remainder keeps the result in 0..10 even when the difference is negative.
    if ((((odd * 7 - even) % 10) + 10) % 10 != d[9])
    {
        return E.Checksum;
    }
    // Second check digit (position 11): the last digit of the sum of the first ten digits.
    var sum = 0;
    for (var i = 0; i < 10; i++)
    {
        sum += d[i];
    }
    return sum % 10 == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("00000000146"));
    Assert.Equal(E.Checksum, Id.Validate("20000000146"));
}

// ==== bulgaria-edinen-grazhdanski-nomer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..6] date, d[6..9] serial (d[8] even for men, odd for women), d[9] check.
    var d = DigitsOf(s);
    // Positions 1-2 are the year within the century.
    var yy = Field(s[0..2]);
    // Positions 3-4 are the month plus a century offset.
    var monthField = Field(s[2..4]);
    // 41-52 means born in the 2000s, 21-32 in the 1800s, 01-12 in the 1900s. Removing the
    // offset gives the real month; out-of-range values are caught by the date check below.
    var (century, month) = monthField > 40
        ? (2000, monthField - 40)
        : monthField > 20
            ? (1800, monthField - 20)
            : (1900, monthField);
    // Positions 5-6 are the day; the full date must exist in that year (else Date).
    if (!IsCalendarDate(century + yy, month, Field(s[4..6])))
    {
        return E.Date;
    }
    // Weights 2 4 8 5 10 9 7 3 6 are the powers of 2 modulo 11 (2^1 .. 2^9). The remainder
    // modulo 11 is the check digit, and a remainder of 10, which is not a single digit, is
    // written as 0 (the extra modulo 10 does exactly that).
    var check = WeightedSum(d, [2, 4, 8, 5, 10, 9, 7, 3, 6]) % 11 % 10;
    // The tenth digit must match; otherwise Checksum.
    return check == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks century months and remainder ten.</summary>
[Fact]
public void ChecksCenturyMonthsAndRemainderTen()
{
    Assert.Null(Id.Validate("9921010012"));
    Assert.Null(Id.Validate("0042290016"));
    Assert.Null(Id.Validate("7501010010"));
    Assert.Equal(E.Date, Id.Validate("0022290016"));
    Assert.Equal(E.Checksum, Id.Validate("7523169264"));
}

// ==== norge-fodselsnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..6] date, d[6..9] individual number, d[9] and d[10] check digits.
    var d = DigitsOf(s);
    // Positions 1-2 are the day and 3-4 the month of birth.
    var day = Field(s[0..2]);
    var month = Field(s[2..4]);
    // A D-number (for people temporarily in Norway) adds 4 to the first day digit, i.e. 40
    // to the day; remove it to get the real day.
    if (day > 40)
    {
        day -= 40;
    }
    // An H-number (a temporary health-care number) adds 40 to the month in the same way.
    if (month > 40)
    {
        month -= 40;
    }
    // Positions 5-6 are the year within the century.
    var yy = Field(s[4..6]);
    // Positions 7-9 are the individual number; its range, together with the year, fixes the
    // century of birth.
    var serial = Field(s[6..9]);
    // Allocation rules:
    //   000-499 -> 1900-1999
    //   500-749 with year 54-99 -> 1854-1899
    //   900-999 with year 40-99 -> 1940-1999
    //   500-999 with year 00-39 -> 2000-2039
    // Any other combination (e.g. 750-899 with year 40 or above) was never allocated, so the
    // birth year cannot be determined and the number is reported as Date.
    int century;
    if (serial < 500)
    {
        century = 1900;
    }
    else if (serial < 750 && yy >= 54)
    {
        century = 1800;
    }
    else if (serial >= 900 && yy >= 40)
    {
        century = 1900;
    }
    else if (yy < 40)
    {
        century = 2000;
    }
    else
    {
        return E.Date;
    }
    // The resulting full date must exist, leap years included (else Date).
    if (!IsCalendarDate(century + yy, month, day))
    {
        return E.Date;
    }
    // Modulus-11 check: 11 minus the weighted sum modulo 11, where 11 (remainder 0) is
    // written as 0. A result of 10 is kept as 10 so it can be rejected below.
    int K(int[] weights)
    {
        var n = 11 - WeightedSum(d, weights) % 11;
        return n == 11 ? 0 : n;
    }
    // The first check digit (position 10) covers the nine date and individual digits.
    var k1 = K([3, 7, 6, 1, 8, 9, 4, 5, 2]);
    // The second check digit (position 11) covers those nine plus the first check digit.
    var k2 = K([5, 4, 3, 2, 7, 6, 5, 4, 3, 2]);
    // Both must match their positions, and neither may be 10, because individual numbers
    // that would produce a two-digit check are skipped when numbers are issued (Checksum).
    if (k1 == d[9] && k2 == d[10] && k1 != 10 && k2 != 10)
    {
        return null;
    }
    return E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Date, Id.Validate("81010750160"));
    Assert.Equal(E.Checksum, Id.Validate("11010750160"));
}

// ==== eesti-isikukood
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var d = DigitsOf(s);
    // The first digit is 1-8: odd for men, even for women, with each pair naming a century
    // (1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s, 7-8 the 2100s). 0 or 9 is Structure.
    if (d[0] is < 1 or > 8)
    {
        return E.Structure;
    }
    // Map each pair of first digits to its century: (d - 1) / 2 is 0, 1, 2 or 3.
    var century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[1..3]), Field(s[3..5]), Field(s[5..7])))
    {
        return E.Date;
    }
    // The eleventh digit is the two-pass Modulus-11 check shared with Lithuania.
    return BalticCheck(d) == d[10] ? null : E.Checksum;
}
/// <summary>
/// The Estonian and Lithuanian check digit over the first ten digits of <paramref name="d"/>:
/// the weighted sum with weights 1 2 3 4 5 6 7 8 9 1 modulo 11; if that remainder is 10 (not a
/// single digit), a second pass with weights 3 4 5 6 7 8 9 1 2 3; and if that is 10 as well,
/// the check is 0.
/// </summary>
private static int BalticCheck(int[] d)
{
    // First pass: first-level weights 1 to 9, then 1 again for the tenth digit.
    var check = WeightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 cannot be written as one digit, so the weights are shifted by two
    // (second-level weights 3 to 9, then 1 to 3) and the remainder taken again.
    if (check == 10)
    {
        check = WeightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If the second pass also gives 10, the check digit is defined as 0.
        if (check == 10)
        {
            check = 0;
        }
    }
    // The resulting single digit, 0 to 9.
    return check;
}
// TESTS
/// <summary>Checks two pass modulus11 and century.</summary>
[Fact]
public void ChecksTwoPassModulus11AndCentury()
{
    Assert.Null(Id.Validate("50002290013"));
    Assert.Null(Id.Validate("37605030064"));
    Assert.Null(Id.Validate("30001010060"));
    Assert.Equal(E.Structure, Id.Validate("97605030299"));
    Assert.Equal(E.Date, Id.Validate("10002290013"));
    Assert.Equal(E.Checksum, Id.Validate("37605030290"));
}

// ==== rodne-cislo
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters); nine (old format) or ten (with check digit), else Length.
    if (CheckDigits(s, 9, 10) is { } shape)
    {
        return shape;
    }
    // Positions 1-2 are the year, 3-4 the month (with offsets), 5-6 the day.
    var yy = Field(s[0..2]);
    var month = Field(s[2..4]);
    var day = Field(s[4..6]);
    // The nine-digit form was only issued before 1954; a nine-digit number with a year of
    // 54 or above is not a shape that exists (Structure).
    if (s.Length == 9 && yy >= 54)
    {
        return E.Structure;
    }
    // Women have 50 added to the month; remove it.
    if (month > 50)
    {
        month -= 50;
    }
    // Since 2004, 20 more is added when all serial numbers for a birth date are used up;
    // remove that too (a woman's month can thus be 71-82).
    if (month > 20)
    {
        month -= 20;
    }
    // Ten-digit numbers started in 1954, so a ten-digit number with a year below 54 is from
    // the 2000s; everything else is from the 1900s.
    var year = s.Length == 10 && yy < 54 ? 2000 + yy : 1900 + yy;
    // The full date must exist in that year (else Date).
    if (!IsCalendarDate(year, month, day))
    {
        return E.Date;
    }
    // The old nine-digit numbers have no check digit, so a valid date is all there is.
    if (s.Length == 9)
    {
        return null;
    }
    // Positions 1-9 and the check digit in position 10.
    var first9 = Number(s[..9]);
    var check = Number(s[9..]);
    // The check digit makes the whole ten-digit number divisible by 11. When the first nine
    // modulo 11 gave 10, no digit could do that, and until 1985 such numbers were issued with
    // a check of 0 instead. Neither case holding is a Checksum error.
    if (Number(s) % 11 == 0 || (first9 % 11 == 10 && check == 0))
    {
        return null;
    }
    return E.Checksum;
}
// TESTS
/// <summary>Checks nine digit overflow month and mod11.</summary>
[Fact]
public void ChecksNineDigitOverflowMonthAndMod11()
{
    Assert.Null(Id.Validate("530101/123"));
    Assert.Equal(E.Structure, Id.Validate("540101/123"));
    Assert.Null(Id.Validate("047101/0012"));
    Assert.Null(Id.Validate("800101/0040"));
    Assert.Equal(E.Date, Id.Validate("010229/0016"));
    Assert.Equal(E.Checksum, Id.Validate("736028/5164"));
}

// ==== magyarorszag-taj-szam
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly nine (else Length).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..8] the serial, d[8] the check digit.
    var d = DigitsOf(s);
    // Odd positions are weighted 3 and even positions 7; the last digit of the weighted sum
    // must equal the ninth digit, otherwise Checksum.
    return WeightedSum(d, [3, 7, 3, 7, 3, 7, 3, 7]) % 10 == d[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks alternating three seven weights.</summary>
[Fact]
public void ChecksAlternatingThreeSevenWeights()
{
    Assert.Null(Id.Validate("111 111 110"));
    Assert.Null(Id.Validate("123 456 788"));
    Assert.Equal(E.Checksum, Id.Validate("111 111 111"));
}

// ==== rossiya-snils
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Positions 1-9 are the insurance number; weight them 9 (leftmost) down to 1 (ninth).
    var sum = WeightedSum(DigitsOf(s), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
    // The two-digit check: the sum itself when it fits in two digits; otherwise the sum
    // modulo 101, where 100 (which needs three digits) is written as 00. Sums of exactly 100
    // or 101 both end up as 00 through this rule.
    var check = sum < 100 ? sum : sum % 101 == 100 ? 0 : sum % 101;
    // Positions 10-11 read as a two-digit number must match; otherwise Checksum.
    return check == Number(s[9..]) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks hundred and hundred one thresholds.</summary>
[Fact]
public void ChecksHundredAndHundredOneThresholds()
{
    Assert.Null(Id.Validate("112-233-445 95"));
    Assert.Null(Id.Validate("22222207800"));
    Assert.Null(Id.Validate("22222207900"));
    Assert.Null(Id.Validate("99999999093"));
    Assert.Equal(E.Checksum, Id.Validate("22222207801"));
}

// ==== suomi-henkilotunnus
private static E? ValidateCompact(string s)
{
    // Work on characters so single positions can be matched directly. Expected shape: eleven
    // ASCII characters; positions 1-6 digits (DDMMYY); position 7 a century sign (+, -, A-F,
    // or U-Y, the extra 1900s signs introduced in 2023); positions 8-10 digits (individual
    // number); position 11 a digit or upper-case check character.
    var ascii = true;
    foreach (var c in s)
    {
        if (c > '\u007f')
        {
            ascii = false;
        }
    }
    var shape = ascii
        && s.Length == 11
        && IsDigits(s[0..6])
        && s[6] is '+' or '-' or (>= 'A' and <= 'F') or (>= 'U' and <= 'Y')
        && IsDigits(s[7..10])
        && s[10] is (>= '0' and <= '9') or (>= 'A' and <= 'Z');
    // A string of the right length (in characters) has a wrong character somewhere, so it is
    // reported as Characters; any other length is Length.
    if (!shape)
    {
        return ScalarCount(s) == 11 ? E.Characters : E.Length;
    }
    // The century sign in position 7: + is the 1800s, A-F the 2000s, - and U-Y the 1900s.
    var century = s[6] switch
    {
        '+' => 1800,
        >= 'A' and <= 'F' => 2000,
        _ => 1900,
    };
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[4..6]), Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Positions 8-10 are the individual number: 002-899 for ordinary numbers (odd for men,
    // even for women). 000 and 001 are unused and 900-999 are temporary numbers (Structure).
    var serial = Field(s[7..10]);
    if (serial is < 2 or > 899)
    {
        return E.Structure;
    }
    // The check is computed on the nine digits DDMMYYZZZ read as one number, with the century
    // sign left out.
    var n = Number(string.Concat(s[0..6], s[7..10]));
    // The 31 check characters: the digits and the letters A-Y without G, I, O, Q and Z, which
    // are left out because they are easily confused with other characters.
    const string table = "0123456789ABCDEFHJKLMNPRSTUVWXY";
    // The remainder modulo 31 picks the character (it is always below 31).
    var index = (int)(n % 31);
    // Position 11 must be that character; otherwise Checksum.
    return table[index] == s[10] ? null : E.Checksum;
}
/// <summary>The number of Unicode scalar values in <paramref name="s"/> (a surrogate pair counts once).</summary>
private static int ScalarCount(string s)
{
    var n = 0;
    for (var i = 0; i < s.Length; i++)
    {
        if (char.IsSurrogatePair(s, i))
        {
            i++;
        }
        n++;
    }
    return n;
}
/// <summary>Spaces removed; see <see cref="Compact"/>.</summary>
private static string CompactUnchecked(string value)
{
    // Only spaces are removed: "-" and "+" are century signs and must stay in the value.
    return value.Replace(" ", string.Empty, StringComparison.Ordinal);
}
// TESTS
/// <summary>Covers prose example.</summary>
[Fact]
public void CoversProseExample()
{
    Assert.Null(Id.Validate("311280-888Y"));
}

/// <summary>Checks century signs serial and leap year.</summary>
[Fact]
public void ChecksCenturySignsSerialAndLeapYear()
{
    Assert.Null(Id.Validate("131052+308T"));
    Assert.Null(Id.Validate("131052U308T"));
    Assert.Null(Id.Validate("290200A002C"));
    Assert.Equal(E.Date, Id.Validate("290200+002C"));
    Assert.Equal(E.Structure, Id.Validate("131052-001B"));
    Assert.Equal(E.Structure, Id.Validate("131052-900T"));
    Assert.Equal(E.Checksum, Id.Validate("131052-308A"));
}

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

// ==== portugal-numero-de-identificacao-fiscal
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly nine (else Length).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..8] the number, d[8] the check digit.
    var d = DigitsOf(s);
    // Weights 9 (leftmost) down to 2 over the first eight digits; check is 11 minus the
    // remainder modulo 11, so 1 to 11.
    var check = 11 - WeightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2]) % 11;
    // 10 and 11 cannot be written as one digit and are both written as 0. The ninth digit
    // must match; otherwise Checksum.
    return (check >= 10 ? 0 : check) == d[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks ten and eleven map to zero.</summary>
[Fact]
public void ChecksTenAndElevenMapToZero()
{
    Assert.Null(Id.Validate("123456789"));
    Assert.Null(Id.Validate("200000080"));
    Assert.Null(Id.Validate("200000020"));
    Assert.Equal(E.Checksum, Id.Validate("123456780"));
}

// ==== latvija-personas-kods
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // New-style codes start with 32 and are otherwise random: no date and no check digit,
    // so nothing more can be verified.
    if (s.StartsWith("32", StringComparison.Ordinal))
    {
        return null;
    }
    // Digit values: d[0..6] DDMMYY, d[6] century, d[7..10] serial, d[10] check digit.
    var d = DigitsOf(s);
    // Position 7 is the century: 0, 1 or 2. Anything higher is Structure.
    if (d[6] > 2)
    {
        return E.Structure;
    }
    // 0 is the 1800s, 1 the 1900s, 2 the 2000s.
    var century = 1800 + d[6] * 100;
    // Positions 5-6 year, 3-4 month, 1-2 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[4..6]), Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Weighted sum of the first ten digits (date, century digit and serial) with the fixed
    // weights 1 6 3 7 9 10 5 8 4 2; signed because it is subtracted next.
    var sum = WeightedSum(d, [1, 6, 3, 7, 9, 10, 5, 8, 4, 2]);
    // The check is (1101 - sum) mod 11, with a result of 10 written as 0 (the final % 10).
    // The sum is at most 9 * 55 = 495, so 1101 - sum is positive; the Euclidean remainder is
    // just safe.
    var check = (((1101 - sum) % 11) + 11) % 11 % 10;
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks modern prefix and legacy century.</summary>
[Fact]
public void ChecksModernPrefixAndLegacyCentury()
{
    Assert.Null(Id.Validate("32009999999"));
    Assert.Null(Id.Validate("290200-20017"));
    Assert.Equal(E.Date, Id.Validate("290200-00017"));
    Assert.Equal(E.Structure, Id.Validate("161175-39997"));
    Assert.Equal(E.Checksum, Id.Validate("161175-19998"));
}

// ==== lietuva-asmens-kodas
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0] century and sex, d[1..7] YYMMDD, d[7..10] serial, d[10] check.
    var d = DigitsOf(s);
    // The first digit is 1-6 (odd men, even women); 0, 7, 8 and 9 are not used (Structure).
    if (d[0] is < 1 or > 6)
    {
        return E.Structure;
    }
    // 1-2 the 1800s, 3-4 the 1900s, 5-6 the 2000s: (d - 1) / 2 is 0, 1 or 2.
    var century = 1800 + (d[0] - 1) / 2 * 100;
    // Positions 2-3 year, 4-5 month, 6-7 day; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[1..3]), Field(s[3..5]), Field(s[5..7])))
    {
        return E.Date;
    }
    // First pass: weights 1 to 9 then 1 over the first ten digits, modulo 11.
    var check = WeightedSum(d, [1, 2, 3, 4, 5, 6, 7, 8, 9, 1]) % 11;
    // A remainder of 10 is not a single digit, so a second pass uses weights shifted by two.
    if (check == 10)
    {
        check = WeightedSum(d, [3, 4, 5, 6, 7, 8, 9, 1, 2, 3]) % 11;
        // If that is 10 as well, the check digit is 0.
        if (check == 10)
        {
            check = 0;
        }
    }
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("03309240064"));
    Assert.Equal(E.Date, Id.Validate("33319240064"));
    Assert.Equal(E.Checksum, Id.Validate("13309240064"));
}

// ==== hrvatska-osobni-identifikacijski-broj
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly eleven (else Length).
    if (CheckDigits(s, 11) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..10] the random number, d[10] the check digit. The OIB carries no
    // date or other meaning, so the check is the only rule.
    var d = DigitsOf(s);
    // ISO 7064 MOD 11,10 is a hybrid system: start with 10, and for each digit add it modulo
    // 10 (with 0 replaced by 10), then double modulo 11.
    var a = 10;
    for (var i = 0; i < 10; i++)
    {
        // Add the digit modulo 10.
        a = (a + d[i]) % 10;
        // Use 10 instead of 0, so the doubling below never collapses to 0.
        if (a == 0)
        {
            a = 10;
        }
        // Double modulo 11.
        a = a * 2 % 11;
    }
    // The check digit is 11 minus the final value, with 10 written as 0.
    var check = 11 - a == 10 ? 0 : 11 - a;
    // The eleventh digit must match; otherwise Checksum.
    return check == d[10] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks iso7064 mod 11 10.</summary>
[Fact]
public void ChecksIso7064Mod1110()
{
    Assert.Null(Id.Validate("69435151530"));
    Assert.Null(Id.Validate("10000000000"));
    Assert.Equal(E.Checksum, Id.Validate("69435151531"));
}

// ==== slovenija-emso
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..7] DDMMYYY, d[7..9] region, d[9..12] serial, d[12] check digit.
    var d = DigitsOf(s);
    // Positions 5-7 are the last three digits of the year of birth.
    var yyy = Field(s[4..7]);
    // Values below 100 are years 2000-2099; values 100-999 are years 1100-1999 (e.g. 976
    // is 1976).
    var year = yyy < 100 ? 2000 + yyy : 1000 + yyy;
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date).
    if (!IsCalendarDate(year, Field(s[2..4]), Field(s[0..2])))
    {
        return E.Date;
    }
    // Weights 7 down to 2, repeated twice, over the first twelve digits; the check is 11
    // minus the remainder modulo 11, with 11 written as 0.
    var check = 11 - WeightedSum(d, [7, 6, 5, 4, 3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if (check == 11)
    {
        check = 0;
    }
    // A check of 10 cannot be written as one digit, so it is never issued; otherwise the
    // thirteenth digit must match. Both failures are Checksum.
    return check != 10 && check == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks millennium year and unissued ten.</summary>
[Fact]
public void ChecksMillenniumYearAndUnissuedTen()
{
    Assert.Null(Id.Validate("2902000500004"));
    Assert.Null(Id.Validate("0101006500030"));
    Assert.Equal(E.Checksum, Id.Validate("0101006500090"));
    Assert.Equal(E.Date, Id.Validate("2902900500004"));
}

// ==== romania-cod-numeric-personal
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0] sex and century, d[1..7] YYMMDD, d[7..9] county, d[9..12] serial,
    // d[12] check digit.
    var d = DigitsOf(s);
    // The first digit is 1-9; 0 is never used (Structure).
    if (d[0] == 0)
    {
        return E.Structure;
    }
    // Positions 8-9 are the county of registration: 01-46 (the counties and the sectors of
    // Bucharest), plus 51 and 52, which were added later. Anything else is Structure.
    var county = Field(s[7..9]);
    if (!(county is >= 1 and <= 46 || county == 51 || county == 52))
    {
        return E.Structure;
    }
    // Positions 4-5 are the month and 6-7 the day of birth.
    var month = Field(s[3..5]);
    var day = Field(s[5..7]);
    // The first digit gives the century for citizens: odd for men, even for women, with
    // 1-2 the 1900s, 3-4 the 1800s and 5-6 the 2000s. For 7-9 (foreign residents and
    // foreigners) the century is not encoded.
    int? century = d[0] switch
    {
        1 or 2 => 1900,
        3 or 4 => 1800,
        5 or 6 => 2000,
        _ => null,
    };
    // With a known century the full date (year from positions 2-3) must exist; without one
    // the month and day only need to exist in some year, 29 February included.
    var dateOk = century is { } c
        ? IsCalendarDate(c + Field(s[1..3]), month, day)
        : IsMonthDay(month, day);
    // An impossible date is reported as Date.
    if (!dateOk)
    {
        return E.Date;
    }
    // The check uses the fixed key 279146358279 as weights over the first twelve digits,
    // modulo 11.
    var remainder = WeightedSum(d, [2, 7, 9, 1, 4, 6, 3, 5, 8, 2, 7, 9]) % 11;
    // A remainder of 10 is written as 1; otherwise the remainder itself is the check digit,
    // which must match position 13 (else Checksum).
    return (remainder == 10 ? 1 : remainder) == d[12] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks counties foreigners and remainder ten.</summary>
[Fact]
public void ChecksCountiesForeignersAndRemainderTen()
{
    Assert.Null(Id.Validate("5000229510010"));
    Assert.Null(Id.Validate("7990229010012"));
    Assert.Null(Id.Validate("1800101010041"));
    Assert.Equal(E.Structure, Id.Validate("0800101221144"));
    Assert.Equal(E.Structure, Id.Validate("1800101471144"));
    Assert.Equal(E.Date, Id.Validate("3000229010010"));
    Assert.Equal(E.Checksum, Id.Validate("1800101221145"));
}

// ==== osterreich-sozialversicherungsnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..3] serial, d[3] check digit, d[4..10] DDMMYY.
    var d = DigitsOf(s);
    // Serial numbers never start with 0 (Structure).
    if (d[0] == 0)
    {
        return E.Structure;
    }
    // Positions 7-8 are the month and 5-6 the day; the year in 9-10 has no century, so the
    // pair only needs to exist in some year, 29 February included (else Date).
    if (!IsMonthDay(Field(s[6..8]), Field(s[4..6])))
    {
        return E.Date;
    }
    // Weights 3 7 9 for the serial, 0 for the check digit itself (position 4), and
    // 5 8 4 2 1 6 for the date; the remainder modulo 11 is the check digit.
    var remainder = WeightedSum(d, [3, 7, 9, 0, 5, 8, 4, 2, 1, 6]) % 11;
    // A remainder of 10 cannot be one digit, so such serials are skipped when issuing;
    // otherwise the fourth digit must match. Both failures are Checksum.
    return remainder != 10 && remainder == d[3] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0237010180"));
}

// ==== island-kennitala
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..6] DDMMYY, d[6..8] random, d[8] check digit, d[9] century.
    var d = DigitsOf(s);
    // The last digit gives the century: 8 the 1800s, 9 the 1900s, 0 the 2000s. Any other
    // value is not used (Structure).
    int century;
    switch (d[9])
    {
        case 8:
            century = 1800;
            break;
        case 9:
            century = 1900;
            break;
        case 0:
            century = 2000;
            break;
        default:
            return E.Structure;
    }
    // Positions 1-2 are the day of birth, or for an organisation the day of founding plus 40.
    var day = Field(s[0..2]);
    // Remove the organisation offset to get the real day.
    if (day > 40)
    {
        day -= 40;
    }
    // Positions 5-6 year and 3-4 month; the full date must exist (else Date).
    if (!IsCalendarDate(century + Field(s[4..6]), Field(s[2..4]), day))
    {
        return E.Date;
    }
    // Weights 3 2 7 6 5 4 3 2 over the first eight digits; the check is 11 minus the
    // remainder modulo 11, with 11 written as 0.
    var check = 11 - WeightedSum(d, [3, 2, 7, 6, 5, 4, 3, 2]) % 11;
    if (check == 11)
    {
        check = 0;
    }
    // A check of 10 is never issued; otherwise the ninth digit must match (else Checksum).
    return check != 10 && check == d[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Checks organisation day century and ten.</summary>
[Fact]
public void ChecksOrganisationDayCenturyAndTen()
{
    Assert.Null(Id.Validate("5201740019"));
    Assert.Null(Id.Validate("2902000080"));
    Assert.Equal(E.Checksum, Id.Validate("1201740709"));
    Assert.Equal(E.Structure, Id.Validate("1201743391"));
    Assert.Equal(E.Date, Id.Validate("2902000088"));
}

// ==== deutschland-krankenversichertennummer
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Always ten characters (else Length).
    if (s.Length != 10)
    {
        return E.Length;
    }
    // Layout: position 1 a letter, positions 2-9 the serial, position 10 the check digit.
    // A letter elsewhere or a digit in front is Structure.
    if (s[0] is < 'A' or > 'Z' || !IsDigits(s[1..]))
    {
        return E.Structure;
    }
    // The letter's place in the alphabet, 1 (A) to 26 (Z).
    var position = s[0] - 'A' + 1;
    // Write that place as two digits (A becomes 0 1, Z becomes 2 6) ...
    var digits = new int[10];
    digits[0] = position / 10;
    digits[1] = position % 10;
    // ... followed by the eight serial digits, giving the ten digits that are checked.
    DigitsOf(s[1..9]).CopyTo(digits, 2);
    // Multiply the ten digits by 1, 2, 1, 2, ... and add the digits of each product (so a
    // doubled 7 = 14 contributes 1 + 4 = 5), as in the Luhn scheme.
    var sum = 0;
    for (var i = 0; i < digits.Length; i++)
    {
        var product = digits[i] * (i % 2 == 0 ? 1 : 2);
        sum += product / 10 + product % 10;
    }
    // The last digit of the sum is the check digit in position 10 (else Checksum).
    return sum % 10 == s[9] - '0' ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Structure, Id.Validate("0123456780"));
}

// ==== polska-numer-identyfikacji-podatkowej
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Digit values: d[0..3] tax office code, d[3..9] serial, d[9] check digit.
    var d = DigitsOf(s);
    // The fixed weights 6 5 7 2 3 4 5 6 7 over the first nine digits, modulo 11.
    var remainder = WeightedSum(d, [6, 5, 7, 2, 3, 4, 5, 6, 7]) % 11;
    // The remainder is the check digit; 10 cannot be one digit, so such numbers are never
    // issued. A mismatch or a 10 is Checksum.
    return remainder != 10 && remainder == d[9] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Checksum, Id.Validate("0234563218"));
}

// ==== united-kingdom-national-insurance-number
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Two prefix letters, six digits and one suffix letter: nine characters (else Length).
    if (s.Length != 9)
    {
        return E.Length;
    }
    // A prefix letter may be any upper-case letter except D, F, I, Q, U and V, which are
    // never used because they are easily misread.
    static bool FirstOk(char c) => c is >= 'A' and <= 'Z' && !"DFIQUV".Contains(c, StringComparison.Ordinal);
    // Positions 1-2: allowed prefix letters, the second additionally not O. Positions 3-8:
    // digits. Position 9: the suffix A, B, C or D.
    var shape = FirstOk(s[0])
        && FirstOk(s[1])
        && s[1] != 'O'
        && IsDigits(s[2..8])
        && s[8] is >= 'A' and <= 'D';
    // Some otherwise valid prefixes are never allocated: BG, GB, NK, KN, TN, NT and ZZ
    // (the last is used for temporary numbers). A bad shape or one of these is Structure.
    if (!shape || s[..2] is "BG" or "GB" or "KN" or "NK" or "NT" or "TN" or "ZZ")
    {
        return E.Structure;
    }
    // There is no check digit, so the shape is all that can be verified.
    return null;
}
// TESTS
/// <summary>Covers prose example.</summary>
[Fact]
public void CoversProseExample()
{
    Assert.Null(Id.Validate("AB123456A"));
}

// ==== danmark-personnummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly ten (else Length).
    if (CheckDigits(s, 10) is { } shape)
    {
        return shape;
    }
    // Positions 5-6 are the year within the century.
    var yy = Field(s[4..6]);
    // Position 7, the first of the four serial digits, encodes the century.
    var d7 = Field(s[6..7]);
    // CPR rules: 0-3 always the 1900s; 4 and 9 the 2000s for years 00-36 and the 1900s for
    // 37-99; 5-8 the 2000s for years 00-57 and the 1800s for 58-99.
    var century = d7 switch
    {
        <= 3 => 1900,
        4 or 9 => yy <= 36 ? 2000 : 1900,
        _ => yy <= 57 ? 2000 : 1800,
    };
    // Positions 3-4 month and 1-2 day; the full date must exist (else Date). The last digit
    // (odd for men, even for women) is not a check digit for numbers issued since 2007, so
    // no checksum is enforced.
    return IsCalendarDate(century + yy, Field(s[2..4]), Field(s[0..2])) ? null : E.Date;
}
// TESTS
/// <summary>Checks seventh digit century matrix.</summary>
[Fact]
public void ChecksSeventhDigitCenturyMatrix()
{
    Assert.Null(Id.Validate("290200-4000"));
    Assert.Equal(E.Date, Id.Validate("290200-0000"));
    Assert.Equal(E.Date, Id.Validate("290258-5000"));
    Assert.Null(Id.Validate("290240-9000"));
}

// ==== espana-codigo-de-identificacion-fiscal
private static E? ValidateCompact(string s)
{
    // Only digits and upper-case letters may appear (else Characters).
    if (!IsUpperAlnum(s))
    {
        return E.Characters;
    }
    // Eight digits plus one letter: nine characters (else Length).
    if (s.Length != 9)
    {
        return E.Length;
    }
    // Positions 1-8 must be digits and position 9 a letter (else Structure).
    if (!IsDigits(s[..8]) || s[8] is < 'A' or > 'Z')
    {
        return E.Structure;
    }
    // The 23 control letters, in the official order: remainder 0 is T, 1 is R, ... 22 is E.
    // I, O and U are left out (and Ñ never appears) to avoid confusion with other characters.
    const string table = "TRWAGMYFPDXBNJZSQVHLCKE";
    // The eight-digit number modulo 23 picks the letter (always below 23).
    var index = (int)(Number(s[..8]) % 23);
    // Position 9 must be that letter; otherwise Checksum.
    return table[index] == s[8] ? null : E.Checksum;
}
// TESTS
/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Null(Id.Validate("99111222J"));
    Assert.Equal(E.Checksum, Id.Validate("99111222M"));
}

// ==== nederland-burgerservice-nummer
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly nine (else Length).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // Signed digit values, because the last digit has a negative weight.
    var d = DigitsOf(s);
    // The 11-proof (elfproef): weights 9 down to 2 for the first eight digits and -1 for the
    // ninth. The -1 distinguishes the BSN from the older bank-account 11-proof.
    var sum = WeightedSum(d, [9, 8, 7, 6, 5, 4, 3, 2, -1]);
    // The sum must be divisible by 11. All zeros (sum 0) would pass trivially but is never
    // issued. Either failure is Checksum.
    return sum % 11 == 0 && sum != 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks elfproef and rejects all zeros.</summary>
[Fact]
public void ChecksElfproefAndRejectsAllZeros()
{
    Assert.Null(Id.Validate("111222333"));
    Assert.Equal(E.Checksum, Id.Validate("000000000"));
    Assert.Equal(E.Checksum, Id.Validate("111222334"));
}

// ==== luxembourg-matricule
private static E? ValidateCompact(string s)
{
    // Only digits (else Characters), exactly thirteen (else Length).
    if (CheckDigits(s, 13) is { } shape)
    {
        return shape;
    }
    // Positions 1-4 are the full year, 5-6 the month and 7-8 the day of birth; the full
    // date must exist (else Date).
    if (!IsCalendarDate(Field(s[0..4]), Field(s[4..6]), Field(s[6..8])))
    {
        return E.Date;
    }
    // Position 12 is a Luhn check digit over positions 1-11, so the first twelve digits
    // together must pass the Luhn test.
    var luhn = LuhnValid(s[..12]);
    // Position 13 is a Verhoeff check digit over the same positions 1-11 (not over the Luhn
    // digit), so it is tested on those eleven followed by the last digit.
    var verhoeff = VerhoeffValid(string.Concat(s[..11], s[12..]));
    // Both check digits must hold; either failing is Checksum.
    return luhn && verhoeff ? null : E.Checksum;
}
// TESTS
/// <summary>Rejects each check digit.</summary>
[Fact]
public void RejectsEachCheckDigit()
{
    // The example with its Luhn digit (position 12) changed from 3 to 4.
    Assert.Equal(E.Checksum, Id.Validate("1893120105742"));
    // The example with its Verhoeff digit (position 13) changed from 2 to 3.
    Assert.Equal(E.Checksum, Id.Validate("1893120105733"));
    // Month 13 does not exist, so the date rule fires before either check digit.
    Assert.Equal(E.Date, Id.Validate("1893130105732"));
}

/// <summary>Covers worked cases.</summary>
[Fact]
public void CoversWorkedCases()
{
    Assert.Equal(E.Length, Id.Validate("189312010573"));
}
