// PhilSys Card Number (PCN) — Philippines.
//
// The C# twin of the Rust crate `pilipinas-philsys-card-number`: same rules, same error kinds, same
// worked examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.PilipinasPhilsysCardNumberError;

namespace PublicProjects;

/// <summary>
/// Why a PhilSys Card Number (PCN) (Philippines) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="PilipinasPhilsysCardNumber.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum PilipinasPhilsysCardNumberError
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
    /// serial). Never reported by this identifier; it exists so that every identifier package has
    /// the same error kinds.
    /// </summary>
    Structure,
}

/// <summary>
/// The exception thrown by <see cref="PilipinasPhilsysCardNumber.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class PilipinasPhilsysCardNumberException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public PilipinasPhilsysCardNumberException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public PilipinasPhilsysCardNumberException(E error)
        : base(PilipinasPhilsysCardNumber.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public PilipinasPhilsysCardNumberException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public PilipinasPhilsysCardNumberException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A PhilSys Card Number (PCN) (Philippines) that has passed Validate, held in its compact form,
/// together with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// Sixteen digits, written NNNN-NNNN-NNNN-NNNN, issued by the Philippine Statistics Authority: the
/// public token of the confidential PhilSys Number (PSN). It encodes nothing about the holder and
/// no check digit is published. Republic Act 11055 forbids collecting the twelve-digit PSN; use the
/// PCN.
/// </para>
/// <para>
/// Sixteen digits, written NNNN-NNNN-NNNN-NNNN: the PhilSys Card Number (PCN) printed on the front
/// of the PhilID, the public token of the confidential twelve-digit PhilSys Number (PSN). It
/// encodes nothing about the holder and no check digit is published. Do not collect the PSN.
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out PilipinasPhilsysCardNumber)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// PilipinasPhilsysCardNumber.Validate("1234-5678-9012-3456"); // null
/// PilipinasPhilsysCardNumber.Parse("1234-5678-9012-3456").Value; // "1234567890123456"
/// </code>
/// </example>
public readonly struct PilipinasPhilsysCardNumber : IEquatable<PilipinasPhilsysCardNumber>, IParsable<PilipinasPhilsysCardNumber>
{
    private readonly string? _value;

    private PilipinasPhilsysCardNumber(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a PhilSys Card Number (PCN) (Philippines). The value is first reduced to its
    /// <see cref="Compact"/> form; the rules then run in order and the first one broken is
    /// returned.
    /// </summary>
    /// <remarks>
    /// The errors this identifier can report, in the order they are tried:
    /// <list type="bullet">
    /// <item><description><c>Characters</c>: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</description></item>
    /// <item><description><c>Length</c>: too few or too many characters once separators are removed.</description></item>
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
    /// The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    /// touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="PilipinasPhilsysCardNumber"/> stores its result. It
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
    /// <exception cref="PilipinasPhilsysCardNumberException">
    /// The identifier breaks a rule; <see cref="PilipinasPhilsysCardNumberException.Error"/> names the first one.
    /// </exception>
    public static PilipinasPhilsysCardNumber Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new PilipinasPhilsysCardNumberException(error);
        }
        return new PilipinasPhilsysCardNumber(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out PilipinasPhilsysCardNumber result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new PilipinasPhilsysCardNumber(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static PilipinasPhilsysCardNumber IParsable<PilipinasPhilsysCardNumber>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out PilipinasPhilsysCardNumber)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<PilipinasPhilsysCardNumber>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out PilipinasPhilsysCardNumber result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(PilipinasPhilsysCardNumber other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is PilipinasPhilsysCardNumber other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(PilipinasPhilsysCardNumber left, PilipinasPhilsysCardNumber right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(PilipinasPhilsysCardNumber left, PilipinasPhilsysCardNumber right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static E? ValidateCompact(string s)
    {
        // Format only: sixteen digits. No check digit is applied because none is published.
        return CheckDigits(s, 16);
    }

    /// <summary>Separators removed; see <see cref="Compact"/>.</summary>
    private static string CompactUnchecked(string value) => StripSeparators(value);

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
