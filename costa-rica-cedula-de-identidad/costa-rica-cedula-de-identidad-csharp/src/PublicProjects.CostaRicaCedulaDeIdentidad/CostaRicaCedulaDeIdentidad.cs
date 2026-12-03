// Identity Card Number — Costa Rica.
//
// The C# twin of the Rust crate `costa-rica-cedula-de-identidad`: same rules, same error kinds,
// same worked examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.CostaRicaCedulaDeIdentidadError;

namespace PublicProjects;

/// <summary>
/// Why a Identity Card Number (Costa Rica) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="CostaRicaCedulaDeIdentidad.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum CostaRicaCedulaDeIdentidadError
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
    /// The check digit or check letter does not match. Never reported by this identifier; it exists
    /// so that every identifier package has the same error kinds.
    /// </summary>
    Checksum,

    /// <summary>
    /// An embedded date of birth that is not a real calendar date. Never reported by this
    /// identifier; it exists so that every identifier package has the same error kinds.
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
/// The exception thrown by <see cref="CostaRicaCedulaDeIdentidad.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class CostaRicaCedulaDeIdentidadException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public CostaRicaCedulaDeIdentidadException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public CostaRicaCedulaDeIdentidadException(E error)
        : base(CostaRicaCedulaDeIdentidad.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public CostaRicaCedulaDeIdentidadException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public CostaRicaCedulaDeIdentidadException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A Identity Card Number (Costa Rica) that has passed Validate, held in its compact form, together
/// with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// A province digit, a volume (tomo) of up to four digits and an entry (asiento) of up to four
/// digits, written P-TTTT-AAAA (1-0613-0584) and often stored as nine or ten digits with the
/// leading zeroes padded. It has no check digit, so only the parts and their lengths can be
/// checked.
/// </para>
/// <para>
/// A province digit (1 to 9), a volume (tomo) and an entry (asiento) of up to four digits each.
/// Written with dashes, each part is checked; written as one number, nine digits (or ten with a
/// leading zero) are required. There is no check digit.
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out CostaRicaCedulaDeIdentidad)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// CostaRicaCedulaDeIdentidad.Validate("1-0613-0584"); // null
/// CostaRicaCedulaDeIdentidad.Parse("1-0613-0584").Value; // "106130584"
/// </code>
/// </example>
public readonly struct CostaRicaCedulaDeIdentidad : IEquatable<CostaRicaCedulaDeIdentidad>, IParsable<CostaRicaCedulaDeIdentidad>
{
    private readonly string? _value;

    private CostaRicaCedulaDeIdentidad(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a Identity Card Number (Costa Rica). The value is first reduced to its
    /// <see cref="Compact"/> form; the rules then run in order and the first one broken is
    /// returned.
    /// </summary>
    /// <remarks>
    /// The errors this identifier can report, in the order they are tried:
    /// <list type="bullet">
    /// <item><description><c>Characters</c>: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</description></item>
    /// <item><description><c>Length</c>: too few or too many characters once separators are removed.</description></item>
    /// <item><description><c>Structure</c>: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</description></item>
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
    /// The identifier as the validator reads it: separators removed (keeps nothing but digits; the
    /// written form P-TTTT-AAAA is checked part by part); nothing else is touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="CostaRicaCedulaDeIdentidad"/> stores its result. It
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
    /// <exception cref="CostaRicaCedulaDeIdentidadException">
    /// The identifier breaks a rule; <see cref="CostaRicaCedulaDeIdentidadException.Error"/> names the first one.
    /// </exception>
    public static CostaRicaCedulaDeIdentidad Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new CostaRicaCedulaDeIdentidadException(error);
        }
        return new CostaRicaCedulaDeIdentidad(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out CostaRicaCedulaDeIdentidad result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new CostaRicaCedulaDeIdentidad(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static CostaRicaCedulaDeIdentidad IParsable<CostaRicaCedulaDeIdentidad>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out CostaRicaCedulaDeIdentidad)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<CostaRicaCedulaDeIdentidad>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out CostaRicaCedulaDeIdentidad result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(CostaRicaCedulaDeIdentidad other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is CostaRicaCedulaDeIdentidad other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(CostaRicaCedulaDeIdentidad left, CostaRicaCedulaDeIdentidad right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(CostaRicaCedulaDeIdentidad left, CostaRicaCedulaDeIdentidad right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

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

    // -----------------------------------------------------------------------------------------
    // Private helpers. Each identifier package carries its own copy of the helpers it uses, so
    // the packages share no code and have no dependencies.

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
}
