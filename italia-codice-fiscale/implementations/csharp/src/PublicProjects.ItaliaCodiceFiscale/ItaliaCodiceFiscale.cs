// Italian Fiscal Code (CF) — Italy.
//
// The C# twin of the Rust crate `italia-codice-fiscale`: same rules, same error kinds, same worked
// examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.ItaliaCodiceFiscaleError;

namespace PublicProjects;

/// <summary>
/// Why a Italian Fiscal Code (CF) (Italy) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="ItaliaCodiceFiscale.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum ItaliaCodiceFiscaleError
{
    /// <summary>
    /// Characters that cannot appear in this identifier. For this identifier: a character outside
    /// the identifier's alphabet, such as a letter where only digits belong, a lower-case letter,
    /// or a symbol.
    /// </summary>
    Characters,

    /// <summary>
    /// The wrong number of characters. For this identifier: too few or too many characters once
    /// separators are removed.
    /// </summary>
    Length,

    /// <summary>
    /// The check digit or check letter does not match. For this identifier: the check digit or
    /// check letter does not match the rest of the number, which usually means a typing mistake.
    /// </summary>
    Checksum,

    /// <summary>
    /// An embedded date of birth that is not a real calendar date. For this identifier: the
    /// embedded date of birth is not a real calendar date.
    /// </summary>
    Date,

    /// <summary>
    /// Another structural rule of the scheme (an unassigned prefix, a reserved block, an impossible
    /// serial). For this identifier: a rule of the scheme is broken, such as an unassigned prefix,
    /// a reserved block, a region code that does not exist, or a serial that is never issued.
    /// </summary>
    Structure,
}

/// <summary>
/// The exception thrown by <see cref="ItaliaCodiceFiscale.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class ItaliaCodiceFiscaleException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public ItaliaCodiceFiscaleException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public ItaliaCodiceFiscaleException(E error)
        : base(ItaliaCodiceFiscale.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public ItaliaCodiceFiscaleException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public ItaliaCodiceFiscaleException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A Italian Fiscal Code (CF) (Italy) that has passed Validate, held in its compact form, together
/// with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// Sixteen-character alphanumeric code issued by the Agenzia delle Entrate, derived from surname (3
/// letters), given name (3 letters), date of birth and sex (5 alphanumeric characters with day +40
/// for women), place of birth (4-character Belfiore code), and a final check letter. Example:
/// RSSMRA62B25E205I.
/// </para>
/// <para>
/// Sixteen upper-case characters: surname and name letters, year, a month letter (ABCDEHLMPRST),
/// the day (plus 40 for a woman), the place code, and a check letter from the odd and even position
/// tables modulo 26. In a case of omocodia a digit is replaced by one of LMNPQRSTUV; it is read
/// back before the date is checked.
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out ItaliaCodiceFiscale)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// ItaliaCodiceFiscale.Validate("RSSMRA85T10A562S"); // null
/// ItaliaCodiceFiscale.Parse("RSSMRA85T10A562S").Value; // "RSSMRA85T10A562S"
/// </code>
/// </example>
public readonly struct ItaliaCodiceFiscale : IEquatable<ItaliaCodiceFiscale>, IParsable<ItaliaCodiceFiscale>
{
    private readonly string? _value;

    private ItaliaCodiceFiscale(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a Italian Fiscal Code (CF) (Italy). The value is first reduced to its
    /// <see cref="Compact"/> form; the rules then run in order and the first one broken is
    /// returned.
    /// </summary>
    /// <remarks>
    /// The errors this identifier can report, in the order they are tried:
    /// <list type="bullet">
    /// <item><description><c>Characters</c>: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</description></item>
    /// <item><description><c>Length</c>: too few or too many characters once separators are removed.</description></item>
    /// <item><description><c>Structure</c>: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</description></item>
    /// <item><description><c>Date</c>: the embedded date of birth is not a real calendar date.</description></item>
    /// <item><description><c>Checksum</c>: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</description></item>
    /// </list>
    /// </remarks>
    /// <param name="value">The identifier as typed or stored, with or without separators.</param>
    /// <returns>
    /// <c>null</c> when every rule passes, otherwise the first rule broken. A passing value is
    /// well formed; it is not proof that the identifier was issued.
    /// </returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    public static E? Validate(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        // Separators are removed first, then the identifier's own rules run on what remains.
        return ValidateCompact(CompactUnchecked(value));
    }

    /// <summary>True when <see cref="Validate"/> accepts the identifier.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool IsValid([NotNullWhen(true)] string? value) =>
        value is not null && Validate(value) is null;

    /// <summary>
    /// The identifier as the validator reads it: separators removed (removes spaces only); nothing
    /// else is touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="ItaliaCodiceFiscale"/> stores its result. It
    /// never fails on a string: validation, not normalization, decides whether a value is
    /// acceptable. Applying it twice gives the same result as applying it once.
    /// </remarks>
    /// <param name="value">The identifier as typed or stored.</param>
    /// <returns>The compact form.</returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    public static string Compact(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        return CompactUnchecked(value);
    }

    /// <summary>
    /// A short lower-case description of a rule, the same text as the Rust crate's
    /// <c>Display</c>. It never carries any part of the input.
    /// </summary>
    /// <param name="error">The rule.</param>
    /// <returns>The fixed description of the rule.</returns>
    public static string Describe(E error) => error switch
    {
        E.Characters => "characters that cannot appear in this identifier",
        E.Length => "the wrong number of characters",
        E.Checksum => "the check digit or check letter does not match",
        E.Date => "an embedded date that is not a real calendar date",
        E.Structure => "a structural rule of the scheme is broken",
        _ => throw new ArgumentOutOfRangeException(nameof(error)),
    };

    /// <summary>Validates the identifier and keeps its <see cref="Compact"/> form.</summary>
    /// <param name="value">The identifier as typed or stored.</param>
    /// <returns>The validated identifier.</returns>
    /// <exception cref="ArgumentNullException"><paramref name="value"/> is null.</exception>
    /// <exception cref="ItaliaCodiceFiscaleException">
    /// The identifier breaks a rule; <see cref="ItaliaCodiceFiscaleException.Error"/> names the first one.
    /// </exception>
    public static ItaliaCodiceFiscale Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new ItaliaCodiceFiscaleException(error);
        }
        return new ItaliaCodiceFiscale(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out ItaliaCodiceFiscale result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new ItaliaCodiceFiscale(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static ItaliaCodiceFiscale IParsable<ItaliaCodiceFiscale>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out ItaliaCodiceFiscale)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<ItaliaCodiceFiscale>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out ItaliaCodiceFiscale result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(ItaliaCodiceFiscale other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is ItaliaCodiceFiscale other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(ItaliaCodiceFiscale left, ItaliaCodiceFiscale right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(ItaliaCodiceFiscale left, ItaliaCodiceFiscale right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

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

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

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

    /// <summary>
    /// True when month and day could be a real day in some year: February allows 29, because the
    /// century of a two-digit year is not always known.
    /// </summary>
    private static bool IsMonthDay(int month, int day) => IsCalendarDate(2000, month, day);
}
