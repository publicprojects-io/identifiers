// Private helper snippets for the C# packages, the C# twins of ../helpers.rs and ../ts/helpers.ts.
// The generator copies into each package only the snippets its validator uses (and their
// dependencies), as private static members of the identifier struct, so every package is
// self-contained and shares no code.
// Format: "// ---- Name: Dep Dep ..." then the snippet.
//
// Every helper gives the same result as its Rust twin for every input, including non-ASCII
// input: the character tests below match ASCII only, as the Rust byte tests do. C# strings are
// UTF-16 like JavaScript's, so a validator that has already checked for ASCII can use
// s.Length where Rust uses s.len().

// ---- StripSeparators:
/// <summary>The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.</summary>
private static string StripSeparators(string value)
{
    var chars = new char[value.Length];
    var n = 0;
    foreach (var c in value)
    {
        if (c is not (' ' or '.' or '-' or '/'))
        {
            chars[n++] = c;
        }
    }
    return new string(chars, 0, n);
}

// ---- IsDigits:
/// <summary>True when <paramref name="s"/> is non-empty and every character is an ASCII digit.</summary>
private static bool IsDigits(string s)
{
    if (s.Length == 0)
    {
        return false;
    }
    foreach (var c in s)
    {
        if (c is < '0' or > '9')
        {
            return false;
        }
    }
    return true;
}

// ---- IsUpper:
/// <summary>True when <paramref name="s"/> is non-empty and every character is an ASCII upper-case letter.</summary>
private static bool IsUpper(string s)
{
    if (s.Length == 0)
    {
        return false;
    }
    foreach (var c in s)
    {
        if (c is < 'A' or > 'Z')
        {
            return false;
        }
    }
    return true;
}

// ---- IsUpperAlnum:
/// <summary>True when <paramref name="s"/> is non-empty and every character is an ASCII digit or upper-case letter.</summary>
private static bool IsUpperAlnum(string s)
{
    if (s.Length == 0)
    {
        return false;
    }
    foreach (var c in s)
    {
        if (c is not ((>= '0' and <= '9') or (>= 'A' and <= 'Z')))
        {
            return false;
        }
    }
    return true;
}

// ---- CheckDigits: IsDigits
/// <summary>
/// Every character a digit (else <c>Characters</c>), and one of the allowed lengths (else
/// <c>Length</c>); <c>null</c> when both hold.
/// </summary>
private static E? CheckDigits(string s, params int[] lengths)
{
    if (!IsDigits(s))
    {
        return E.Characters;
    }
    if (Array.IndexOf(lengths, s.Length) < 0)
    {
        return E.Length;
    }
    return null;
}

// ---- DigitsOf:
/// <summary>The value of each character of an all-digit string.</summary>
private static int[] DigitsOf(string s)
{
    var digits = new int[s.Length];
    for (var i = 0; i < s.Length; i++)
    {
        digits[i] = s[i] - '0';
    }
    return digits;
}

// ---- Number:
/// <summary>The decimal value of an all-digit string; a value too large for a long saturates.</summary>
private static long Number(string s)
{
    long n = 0;
    foreach (var c in s)
    {
        long d = (c - '0') & 0xFFFF;
        n = n > (long.MaxValue - d) / 10 ? long.MaxValue : n * 10 + d;
    }
    return n;
}

// ---- Field: Number
/// <summary>The decimal value of a short all-digit field (a day, a month, a year).</summary>
private static int Field(string s) => (int)Math.Min(Number(s), int.MaxValue);

// ---- WeightedSum:
/// <summary>The sum of each digit times its weight, over as many digits as both lists have.</summary>
private static int WeightedSum(int[] digits, int[] weights)
{
    var sum = 0;
    var n = Math.Min(digits.Length, weights.Length);
    for (var i = 0; i < n; i++)
    {
        sum += digits[i] * weights[i];
    }
    return sum;
}

// ---- Modulo:
/// <summary><paramref name="digits"/> (an all-digit string) modulo <paramref name="n"/>, digit by digit, so a long number stays exact.</summary>
private static int Modulo(string digits, int n)
{
    var r = 0;
    foreach (var c in digits)
    {
        r = (r * 10 + (c - '0')) % n;
    }
    return r;
}

// ---- LuhnValid: IsDigits
/// <summary>True when <paramref name="digits"/> (check digit last) passes the Luhn check (ISO/IEC 7812-1).</summary>
private static bool LuhnValid(string digits)
{
    if (!IsDigits(digits))
    {
        return false;
    }
    var sum = 0;
    for (var i = 0; i < digits.Length; i++)
    {
        var d = digits[digits.Length - 1 - i] - '0';
        if (i % 2 == 1)
        {
            d *= 2;
            if (d > 9)
            {
                d -= 9;
            }
        }
        sum += d;
    }
    return sum % 10 == 0;
}

// ---- VerhoeffValid: IsDigits
/// <summary>True when <paramref name="digits"/> (check digit last) passes the Verhoeff check.</summary>
private static bool VerhoeffValid(string digits)
{
    int[][] d =
    [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
        [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
        [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
        [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
        [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
        [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
        [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
        [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
    ];
    int[][] p =
    [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
        [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
        [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
        [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
        [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
        [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
        [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
    ];
    if (!IsDigits(digits))
    {
        return false;
    }
    var c = 0;
    for (var i = 0; i < digits.Length; i++)
    {
        c = d[c][p[i % 8][digits[digits.Length - 1 - i] - '0']];
    }
    return c == 0;
}

// ---- IsCalendarDate:
/// <summary>True when year, month (1 to 12) and day name a real calendar day; the year is a full year.</summary>
private static bool IsCalendarDate(int year, int month, int day)
{
    var leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    var last = month switch
    {
        1 or 3 or 5 or 7 or 8 or 10 or 12 => 31,
        4 or 6 or 9 or 11 => 30,
        2 => leap ? 29 : 28,
        _ => 0,
    };
    return day >= 1 && day <= last;
}

// ---- IsMonthDay: IsCalendarDate
/// <summary>
/// True when month and day could be a real day in some year: February allows 29, because the
/// century of a two-digit year is not always known.
/// </summary>
private static bool IsMonthDay(int month, int day) => IsCalendarDate(2000, month, day);
