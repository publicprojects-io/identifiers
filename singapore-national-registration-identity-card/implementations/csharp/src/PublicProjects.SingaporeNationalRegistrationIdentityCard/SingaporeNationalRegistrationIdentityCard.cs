// National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) — Singapore.
//
// The C# twin of the Rust crate `singapore-national-registration-identity-card`: same rules, same
// error kinds, same worked examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.SingaporeNationalRegistrationIdentityCardError;

namespace PublicProjects;

/// <summary>
/// Why a National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="SingaporeNationalRegistrationIdentityCard.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum SingaporeNationalRegistrationIdentityCardError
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
/// The exception thrown by <see cref="SingaporeNationalRegistrationIdentityCard.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class SingaporeNationalRegistrationIdentityCardException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public SingaporeNationalRegistrationIdentityCardException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public SingaporeNationalRegistrationIdentityCardException(E error)
        : base(SingaporeNationalRegistrationIdentityCard.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public SingaporeNationalRegistrationIdentityCardException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public SingaporeNationalRegistrationIdentityCardException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN)
/// (Singapore) that has passed Validate, held in its compact form, together with the static
/// functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// One letter (S or T for citizens/permanent residents born before/after 2000; F or G for long-term
/// foreign residents; M for newer FIN series), seven digits, and a trailing check letter. The check
/// letter is computed by multiplying the seven digits by fixed weights (2,7,6,5,4,3,2), summing the
/// products (adding 4 for a G/T prefix or 3 for an M prefix), taking the sum Modulus 11, and
/// mapping (10 - remainder) through a lookup table to a letter.
/// </para>
/// <para>
/// A prefix letter (S or T for citizens and permanent residents, F or G for foreigners), seven
/// digits and a check letter: the weights 2 7 6 5 4 3 2 (plus 4 for T and G) modulo 11, looked up
/// in JZIHGFEDCBA (S, T) or XWUTRQPNMLK (F, G).
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out SingaporeNationalRegistrationIdentityCard)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// SingaporeNationalRegistrationIdentityCard.Validate("S1234567D"); // null
/// SingaporeNationalRegistrationIdentityCard.Parse("S1234567D").Value; // "S1234567D"
/// </code>
/// </example>
public readonly struct SingaporeNationalRegistrationIdentityCard : IEquatable<SingaporeNationalRegistrationIdentityCard>, IParsable<SingaporeNationalRegistrationIdentityCard>
{
    private readonly string? _value;

    private SingaporeNationalRegistrationIdentityCard(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a National Registration Identity Card Number (NRIC) / Foreign Identification Number (FIN) (Singapore). The value is first reduced to its
    /// <see cref="Compact"/> form; the rules then run in order and the first one broken is
    /// returned.
    /// </summary>
    /// <remarks>
    /// The errors this identifier can report, in the order they are tried:
    /// <list type="bullet">
    /// <item><description><c>Characters</c>: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</description></item>
    /// <item><description><c>Length</c>: too few or too many characters once separators are removed.</description></item>
    /// <item><description><c>Structure</c>: a rule of the scheme is broken, such as an unassigned prefix, a reserved block, a region code that does not exist, or a serial that is never issued.</description></item>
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
    /// The identifier with its separators (space, dot, dash, slash) removed; nothing else is
    /// touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="SingaporeNationalRegistrationIdentityCard"/> stores its result. It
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
    /// <exception cref="SingaporeNationalRegistrationIdentityCardException">
    /// The identifier breaks a rule; <see cref="SingaporeNationalRegistrationIdentityCardException.Error"/> names the first one.
    /// </exception>
    public static SingaporeNationalRegistrationIdentityCard Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new SingaporeNationalRegistrationIdentityCardException(error);
        }
        return new SingaporeNationalRegistrationIdentityCard(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out SingaporeNationalRegistrationIdentityCard result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new SingaporeNationalRegistrationIdentityCard(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static SingaporeNationalRegistrationIdentityCard IParsable<SingaporeNationalRegistrationIdentityCard>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out SingaporeNationalRegistrationIdentityCard)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<SingaporeNationalRegistrationIdentityCard>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out SingaporeNationalRegistrationIdentityCard result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(SingaporeNationalRegistrationIdentityCard other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is SingaporeNationalRegistrationIdentityCard other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(SingaporeNationalRegistrationIdentityCard left, SingaporeNationalRegistrationIdentityCard right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(SingaporeNationalRegistrationIdentityCard left, SingaporeNationalRegistrationIdentityCard right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static E? ValidateCompact(string s)
    {
        // Only upper-case letters and digits occur in an NRIC or FIN; anything else is Characters.
        if (!IsUpperAlnum(s))
        {
            return E.Characters;
        }
        // Prefix letter, seven digits and check letter: nine characters.
        if (s.Length != 9)
        {
            return E.Length;
        }
        // Position 1 is the prefix (S/T: NRIC for citizens and PRs born before / from 2000;
        // F/G: FIN for foreigners issued before / from 2000), positions 2-8 are digits and
        // position 9 is a letter. Characters in the wrong places are Structure.
        if (s[0] is not ('S' or 'T' or 'F' or 'G') || !IsDigits(s[1..8]) || s[8] is not (>= 'A' and <= 'Z'))
        {
            return E.Structure;
        }
        // The 2000s series (T and G) adds 4 to the weighted sum so that the check letters differ
        // from the 1900s series (S and F) for the same seven digits.
        var offset = s[0] is 'T' or 'G' ? 4 : 0;
        // The seven digits are weighted 2 7 6 5 4 3 2 from the left.
        var sum = WeightedSum(DigitsOf(s[1..8]), [2, 7, 6, 5, 4, 3, 2]) + offset;
        // The remainder modulo 11 (0 to 10) indexes a check-letter table: JZIHGFEDCBA for NRICs
        // (S, T) and XWUTRQPNMLK for FINs (F, G). Remainder 0 gives J or X, 10 gives A or K.
        var table = s[0] is 'S' or 'T' ? "JZIHGFEDCBA" : "XWUTRQPNMLK";
        // The looked-up letter must equal the ninth character, else Checksum.
        return table[sum % 11] == s[8] ? null : E.Checksum;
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
}
