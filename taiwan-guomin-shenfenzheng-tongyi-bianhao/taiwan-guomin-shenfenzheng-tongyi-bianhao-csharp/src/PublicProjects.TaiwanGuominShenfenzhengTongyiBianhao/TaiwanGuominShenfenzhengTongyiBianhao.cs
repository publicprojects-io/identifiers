// National Identification Card Number — Taiwan.
//
// The C# twin of the Rust crate `taiwan-guomin-shenfenzheng-tongyi-bianhao`: same rules, same error
// kinds, same worked examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.TaiwanGuominShenfenzhengTongyiBianhaoError;

namespace PublicProjects;

/// <summary>
/// Why a National Identification Card Number (Taiwan) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="TaiwanGuominShenfenzhengTongyiBianhao.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum TaiwanGuominShenfenzhengTongyiBianhaoError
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
/// The exception thrown by <see cref="TaiwanGuominShenfenzhengTongyiBianhao.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class TaiwanGuominShenfenzhengTongyiBianhaoException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public TaiwanGuominShenfenzhengTongyiBianhaoException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public TaiwanGuominShenfenzhengTongyiBianhaoException(E error)
        : base(TaiwanGuominShenfenzhengTongyiBianhao.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public TaiwanGuominShenfenzhengTongyiBianhaoException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public TaiwanGuominShenfenzhengTongyiBianhaoException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A National Identification Card Number (Taiwan) that has passed Validate, held in its compact
/// form, together with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// One uppercase letter for the household-registration office, then nine digits. The first digit is
/// 1 for a male and 2 for a female citizen (8 or 9 for a foreign resident), and the last digit is a
/// check digit. The letter is converted to a two-digit number (A=10, B=11 and so on in the official
/// order A-H, J-N, P-V, X, Y, W, Z, I, O), the eleven resulting digits are multiplied by the
/// weights 1,9,8,7,6,5,4,3,2,1,1, and the sum must be a multiple of 10.
/// </para>
/// <para>
/// A letter for the issuing office, a digit 1, 2, 8 or 9, seven digits, and a check digit. The
/// letter becomes a two-digit number (A=10 ... in the order ABCDEFGHJKLMNPQRSTUVXYWZIO) and the
/// eleven digits times 1 9 8 7 6 5 4 3 2 1 1 must sum to a multiple of 10.
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out TaiwanGuominShenfenzhengTongyiBianhao)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// TaiwanGuominShenfenzhengTongyiBianhao.Validate("A123456789"); // null
/// TaiwanGuominShenfenzhengTongyiBianhao.Parse("A123456789").Value; // "A123456789"
/// </code>
/// </example>
public readonly struct TaiwanGuominShenfenzhengTongyiBianhao : IEquatable<TaiwanGuominShenfenzhengTongyiBianhao>, IParsable<TaiwanGuominShenfenzhengTongyiBianhao>
{
    private readonly string? _value;

    private TaiwanGuominShenfenzhengTongyiBianhao(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a National Identification Card Number (Taiwan). The value is first reduced to its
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
    /// <see cref="Validate"/> calls this first, and <see cref="TaiwanGuominShenfenzhengTongyiBianhao"/> stores its result. It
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
    /// <exception cref="TaiwanGuominShenfenzhengTongyiBianhaoException">
    /// The identifier breaks a rule; <see cref="TaiwanGuominShenfenzhengTongyiBianhaoException.Error"/> names the first one.
    /// </exception>
    public static TaiwanGuominShenfenzhengTongyiBianhao Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new TaiwanGuominShenfenzhengTongyiBianhaoException(error);
        }
        return new TaiwanGuominShenfenzhengTongyiBianhao(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out TaiwanGuominShenfenzhengTongyiBianhao result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new TaiwanGuominShenfenzhengTongyiBianhao(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static TaiwanGuominShenfenzhengTongyiBianhao IParsable<TaiwanGuominShenfenzhengTongyiBianhao>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out TaiwanGuominShenfenzhengTongyiBianhao)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<TaiwanGuominShenfenzhengTongyiBianhao>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out TaiwanGuominShenfenzhengTongyiBianhao result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(TaiwanGuominShenfenzhengTongyiBianhao other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is TaiwanGuominShenfenzhengTongyiBianhao other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(TaiwanGuominShenfenzhengTongyiBianhao left, TaiwanGuominShenfenzhengTongyiBianhao right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(TaiwanGuominShenfenzhengTongyiBianhao left, TaiwanGuominShenfenzhengTongyiBianhao right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

    private static E? ValidateCompact(string s)
    {
        // Only upper-case letters and digits occur; anything else is Characters.
        if (!IsUpperAlnum(s))
        {
            return E.Characters;
        }
        // One letter and nine digits: ten characters.
        if (s.Length != 10)
        {
            return E.Length;
        }
        // Position 1 is the letter of the city or county of first registration. Position 2 is the
        // sex: 1 male and 2 female for nationals, 8 and 9 for resident foreigners (new-style
        // ARC numbers). Positions 2-10 must all be digits. A wrong kind of character is Structure.
        if (s[0] is not (>= 'A' and <= 'Z') || s[1] is not ('1' or '2' or '8' or '9') || !IsDigits(s[1..]))
        {
            return E.Structure;
        }
        // The letters in code order: A=10, B=11, ... H=17, J=18, ... (I, O, W and Z were added later
        // and sit out of alphabetical order, I=34 and O=35).
        const string letters = "ABCDEFGHJKLMNPQRSTUVXYWZIO";
        // The two-digit code for the first letter (its index in that order plus 10).
        var code = Math.Max(letters.IndexOf(s[0], StringComparison.Ordinal), 0) + 10;
        // The nine digits after the letter: sex digit, seven serial digits, check digit.
        var d = DigitsOf(s[1..]);
        // Weights 1 and 9 apply to the tens and units of the letter code, 8 down to 1 to the next
        // eight digits, and 1 to the check digit d[8].
        var sum = (code / 10) + (code % 10 * 9) + WeightedSum(d, [8, 7, 6, 5, 4, 3, 2, 1]) + d[8];
        // The total must be a multiple of 10, else Checksum.
        return sum % 10 == 0 ? null : E.Checksum;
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
