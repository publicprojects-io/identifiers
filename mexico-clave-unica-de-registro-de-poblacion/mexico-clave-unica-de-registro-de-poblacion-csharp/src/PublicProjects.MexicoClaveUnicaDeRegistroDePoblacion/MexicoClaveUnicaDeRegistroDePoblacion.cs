// Unique Population Registry Code (CURP) — Mexico.
//
// The C# twin of the Rust crate `mexico-clave-unica-de-registro-de-poblacion`: same rules, same
// error kinds, same worked examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.MexicoClaveUnicaDeRegistroDePoblacionError;

namespace PublicProjects;

/// <summary>
/// Why a Unique Population Registry Code (CURP) (Mexico) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="MexicoClaveUnicaDeRegistroDePoblacion.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum MexicoClaveUnicaDeRegistroDePoblacionError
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
/// The exception thrown by <see cref="MexicoClaveUnicaDeRegistroDePoblacion.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class MexicoClaveUnicaDeRegistroDePoblacionException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public MexicoClaveUnicaDeRegistroDePoblacionException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public MexicoClaveUnicaDeRegistroDePoblacionException(E error)
        : base(MexicoClaveUnicaDeRegistroDePoblacion.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public MexicoClaveUnicaDeRegistroDePoblacionException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public MexicoClaveUnicaDeRegistroDePoblacionException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A Unique Population Registry Code (CURP) (Mexico) that has passed Validate, held in its compact
/// form, together with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// Eighteen-character alphanumeric code built from name, date of birth, sex, and state of birth:
/// first letter of the first surname plus its first internal vowel; first letter of the second
/// surname (or X if none); first letter of the given name; six-digit date of birth (YYMMDD); H or M
/// for sex (X for non-binary); a two-letter state code (NE for those born abroad); a consonant from
/// each of the first surname, second surname, and given name; then a disambiguating character and a
/// trailing check digit. Required to register with IMSS, ISSSTE, and other public health
/// institutions.
/// </para>
/// <para>
/// Eighteen characters: four letters, YYMMDD, a sex letter (H, M or X), a five-letter state and
/// consonant block, a disambiguating character, and a check digit from the position-weighted (18
/// down to 2) values in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ, 10 minus the sum modulo 10.
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out MexicoClaveUnicaDeRegistroDePoblacion)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// MexicoClaveUnicaDeRegistroDePoblacion.Validate("GODE561231HDFRRN00"); // null
/// MexicoClaveUnicaDeRegistroDePoblacion.Parse("GODE561231HDFRRN00").Value; // "GODE561231HDFRRN00"
/// </code>
/// </example>
public readonly struct MexicoClaveUnicaDeRegistroDePoblacion : IEquatable<MexicoClaveUnicaDeRegistroDePoblacion>, IParsable<MexicoClaveUnicaDeRegistroDePoblacion>
{
    private readonly string? _value;

    private MexicoClaveUnicaDeRegistroDePoblacion(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a Unique Population Registry Code (CURP) (Mexico). The value is first reduced to its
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
    /// The identifier as the validator reads it: separators removed (none; the value is taken
    /// exactly as given); nothing else is touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="MexicoClaveUnicaDeRegistroDePoblacion"/> stores its result. It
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
    /// <exception cref="MexicoClaveUnicaDeRegistroDePoblacionException">
    /// The identifier breaks a rule; <see cref="MexicoClaveUnicaDeRegistroDePoblacionException.Error"/> names the first one.
    /// </exception>
    public static MexicoClaveUnicaDeRegistroDePoblacion Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new MexicoClaveUnicaDeRegistroDePoblacionException(error);
        }
        return new MexicoClaveUnicaDeRegistroDePoblacion(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out MexicoClaveUnicaDeRegistroDePoblacion result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new MexicoClaveUnicaDeRegistroDePoblacion(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static MexicoClaveUnicaDeRegistroDePoblacion IParsable<MexicoClaveUnicaDeRegistroDePoblacion>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out MexicoClaveUnicaDeRegistroDePoblacion)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<MexicoClaveUnicaDeRegistroDePoblacion>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out MexicoClaveUnicaDeRegistroDePoblacion result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(MexicoClaveUnicaDeRegistroDePoblacion other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is MexicoClaveUnicaDeRegistroDePoblacion other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(MexicoClaveUnicaDeRegistroDePoblacion left, MexicoClaveUnicaDeRegistroDePoblacion right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(MexicoClaveUnicaDeRegistroDePoblacion left, MexicoClaveUnicaDeRegistroDePoblacion right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static E? ValidateCompact(string s)
    {
        // Character set: digits, upper-case ASCII letters and Ñ, the full CURP alphabet. Anything
        // else (lower case, spaces, punctuation) is Characters.
        if (s.Length == 0)
        {
            return E.Characters;
        }
        foreach (var c in s)
        {
            if (c is not ((>= '0' and <= '9') or (>= 'A' and <= 'Z') or 'Ñ'))
            {
                return E.Characters;
            }
        }
        // Count characters, not bytes, since Ñ takes two bytes in UTF-8. A CURP is 18 characters.
        // (Every accepted character is a single UTF-16 unit, so the string length is that count.)
        if (s.Length != 18)
        {
            return E.Length;
        }
        // RENAPO replaces Ñ with X when building a CURP, so although Ñ is in the checksum alphabet a
        // real CURP is plain ASCII; a Ñ is reported as Structure. This also makes indexing safe.
        if (s.Contains('Ñ'))
        {
            return E.Structure;
        }
        // Positions: 1-4 letters from the surnames and given name, 5-10 the birth date YYMMDD,
        // 11 the sex (H hombre, M mujer, X non-binary), 12-13 the state of birth and 14-16 internal
        // consonants of the names (five letters together), 17 a digit or letter that tells apart
        // people with the same data (and marks the century), 18 the check digit.
        var shape = IsUpper(s[..4])
            && IsDigits(s[4..10])
            && s[10] is 'H' or 'M' or 'X'
            && IsUpper(s[11..16])
            && IsUpperAlnum(s[16..17])
            && s[17] is >= '0' and <= '9';
        // A character of the right kind in the wrong place is Structure.
        if (!shape)
        {
            return E.Structure;
        }
        // Positions 7-8 are the month and 9-10 the day of birth. The year has no encoded century
        // here, so 29 February is accepted for any year; an impossible day is Date.
        if (!IsMonthDay(Field(s[6..8]), Field(s[8..10])))
        {
            return E.Date;
        }
        // Each character's value is its index in 0123456789ABCDEFGHIJKLMNÑOPQRSTUVWXYZ: digits are
        // 0-9, A to N are 10-23, Ñ would be 24, so O to Z are shifted by one to 25-36.
        static int Value(char c) => c switch
        {
            >= '0' and <= '9' => c - '0',
            >= 'A' and <= 'N' => c - 'A' + 10,
            _ => c - 'A' + 11,
        };
        // The first 17 characters are weighted 18 for the first down to 2 for the seventeenth.
        var sum = 0;
        for (var i = 0; i < 17; i++)
        {
            sum += Value(s[i]) * (18 - i);
        }
        // The check digit is 10 minus the sum modulo 10, with 10 written as 0; mismatch is Checksum.
        return (10 - (sum % 10)) % 10 == s[17] - '0' ? null : E.Checksum;
    }
    private static string CompactUnchecked(string value)
    {
        // A CURP has no separators to strip, so the value is used exactly as given.
        return value;
    }

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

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

    /// <summary>The decimal value of a short all-digit field (a day, a month, a year).</summary>
    private static int Field(string s) => (int)Math.Min(Number(s), int.MaxValue);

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
