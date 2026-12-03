// French Social Security Number (NIR) — France.
//
// The C# twin of the Rust crate `france-numero-d-identification-au-repertoire`: same rules, same
// error kinds, same worked examples. The contract is in spec/index.md.

using System;
using System.Diagnostics.CodeAnalysis;
using E = PublicProjects.FranceNumeroDIdentificationAuRepertoireError;

namespace PublicProjects;

/// <summary>
/// Why a French Social Security Number (NIR) (France) failed validation: which rule it broke.
/// </summary>
/// <remarks>
/// <see cref="FranceNumeroDIdentificationAuRepertoire.Validate"/> reports the first rule broken. The members are the same in every
/// identifier package of this family, and match the Rust crates' <c>Error</c> variants. A value
/// carries no part of the rejected input, so it is safe to log.
/// </remarks>
public enum FranceNumeroDIdentificationAuRepertoireError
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
/// The exception thrown by <see cref="FranceNumeroDIdentificationAuRepertoire.Parse(string)"/>. Its <see cref="Error"/> names the
/// rule that failed, and its message is the fixed description of that rule: it never carries any
/// part of the rejected input, so it is safe to log.
/// </summary>
public sealed class FranceNumeroDIdentificationAuRepertoireException : FormatException
{
    /// <summary>Makes the exception for a failed validation with an unspecified rule.</summary>
    public FranceNumeroDIdentificationAuRepertoireException()
        : this(E.Characters)
    {
    }

    /// <summary>Makes the exception for one rule.</summary>
    /// <param name="error">The rule that failed.</param>
    public FranceNumeroDIdentificationAuRepertoireException(E error)
        : base(FranceNumeroDIdentificationAuRepertoire.Describe(error))
    {
        Error = error;
    }

    /// <summary>Makes the exception with a custom message.</summary>
    /// <param name="message">The message.</param>
    public FranceNumeroDIdentificationAuRepertoireException(string message)
        : base(message)
    {
    }

    /// <summary>Makes the exception with a custom message and an inner exception.</summary>
    /// <param name="message">The message.</param>
    /// <param name="innerException">The exception that caused this one.</param>
    public FranceNumeroDIdentificationAuRepertoireException(string message, Exception innerException)
        : base(message, innerException)
    {
    }

    /// <summary>The rule that failed.</summary>
    public E Error { get; }
}

/// <summary>
/// A French Social Security Number (NIR) (France) that has passed Validate, held in its compact
/// form, together with the static functions that validate one.
/// </summary>
/// <remarks>
/// <para>
/// Thirteen-digit "meaningful" code plus a two-digit check key, managed by INSEE in the Répertoire
/// National d'Identification des Personnes Physiques (RNIPP). It encodes sex (1 male, 2 female),
/// year and month of birth, INSEE département and commune of birth, and a serial number; commonly
/// called the French social security number.
/// </para>
/// <para>
/// Fifteen characters: a thirteen-character body (sex, birth year and month, department, commune,
/// order; Corsica's department is 2A or 2B) and a two-digit key equal to 97 minus the body modulo
/// 97, with 2A read as 19 and 2B as 18.
/// </para>
/// <para>
/// The only ways to make a value are <see cref="Parse(string)"/> and
/// <see cref="TryParse(string?, out FranceNumeroDIdentificationAuRepertoire)"/>, and each validates first, so holding one proves the
/// value is well formed. Equality uses the compact form, so two spellings of the same identifier
/// are equal. A valid value is well formed; it does not prove that the identifier was issued.
/// </para>
/// </remarks>
/// <example>
/// <code>
/// FranceNumeroDIdentificationAuRepertoire.Validate("2 55 08 14 168 025 38"); // null
/// FranceNumeroDIdentificationAuRepertoire.Parse("2 55 08 14 168 025 38").Value; // "255081416802538"
/// </code>
/// </example>
public readonly struct FranceNumeroDIdentificationAuRepertoire : IEquatable<FranceNumeroDIdentificationAuRepertoire>, IParsable<FranceNumeroDIdentificationAuRepertoire>
{
    private readonly string? _value;

    private FranceNumeroDIdentificationAuRepertoire(string value)
    {
        _value = value;
    }

    /// <summary>The identifier in its <see cref="Compact"/> form.</summary>
    /// <remarks>The <c>default</c> value, which was never validated, gives an empty string.</remarks>
    public string Value => _value ?? string.Empty;

    /// <summary>
    /// Validates a French Social Security Number (NIR) (France). The value is first reduced to its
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
    /// The identifier as the validator reads it: separators removed (also upper-cases nothing;
    /// Corsica's 2A and 2B must be upper case); nothing else is touched.
    /// </summary>
    /// <remarks>
    /// <see cref="Validate"/> calls this first, and <see cref="FranceNumeroDIdentificationAuRepertoire"/> stores its result. It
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
    /// <exception cref="FranceNumeroDIdentificationAuRepertoireException">
    /// The identifier breaks a rule; <see cref="FranceNumeroDIdentificationAuRepertoireException.Error"/> names the first one.
    /// </exception>
    public static FranceNumeroDIdentificationAuRepertoire Parse(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        string normalized = CompactUnchecked(value);
        if (ValidateCompact(normalized) is { } error)
        {
            throw new FranceNumeroDIdentificationAuRepertoireException(error);
        }
        return new FranceNumeroDIdentificationAuRepertoire(normalized);
    }

    /// <summary>Validates the identifier and, when it passes, keeps its compact form.</summary>
    /// <param name="value">The identifier as typed or stored; null is not valid.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    /// <returns>Whether the identifier is well formed.</returns>
    public static bool TryParse([NotNullWhen(true)] string? value, out FranceNumeroDIdentificationAuRepertoire result)
    {
        if (value is not null)
        {
            string normalized = CompactUnchecked(value);
            if (ValidateCompact(normalized) is null)
            {
                result = new FranceNumeroDIdentificationAuRepertoire(normalized);
                return true;
            }
        }
        result = default;
        return false;
    }

    /// <inheritdoc cref="Parse(string)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    static FranceNumeroDIdentificationAuRepertoire IParsable<FranceNumeroDIdentificationAuRepertoire>.Parse(string s, IFormatProvider? provider) => Parse(s);

    /// <inheritdoc cref="TryParse(string?, out FranceNumeroDIdentificationAuRepertoire)"/>
    /// <param name="s">The identifier as typed or stored.</param>
    /// <param name="provider">Ignored: the rules do not depend on culture.</param>
    /// <param name="result">The validated identifier, or <c>default</c> when it is invalid.</param>
    static bool IParsable<FranceNumeroDIdentificationAuRepertoire>.TryParse([NotNullWhen(true)] string? s, IFormatProvider? provider, out FranceNumeroDIdentificationAuRepertoire result) =>
        TryParse(s, out result);

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="other">The other identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public bool Equals(FranceNumeroDIdentificationAuRepertoire other) => string.Equals(Value, other.Value, StringComparison.Ordinal);

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is FranceNumeroDIdentificationAuRepertoire other && Equals(other);

    /// <inheritdoc/>
    public override int GetHashCode() => StringComparer.Ordinal.GetHashCode(Value);

    /// <summary>The <see cref="Compact"/> form, without separators.</summary>
    /// <returns>The compact form.</returns>
    public override string ToString() => Value;

    /// <summary>True when both hold the same compact form.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two are equal.</returns>
    public static bool operator ==(FranceNumeroDIdentificationAuRepertoire left, FranceNumeroDIdentificationAuRepertoire right) => left.Equals(right);

    /// <summary>True when the two hold different compact forms.</summary>
    /// <param name="left">The first identifier.</param>
    /// <param name="right">The second identifier.</param>
    /// <returns>Whether the two differ.</returns>
    public static bool operator !=(FranceNumeroDIdentificationAuRepertoire left, FranceNumeroDIdentificationAuRepertoire right) => !left.Equals(right);

    // -----------------------------------------------------------------------------------------
    // The validator. It receives the compact form and applies the scheme's rules in order,
    // returning the first rule broken, or null when every rule passes. It returns exactly what
    // the Rust crate's validator returns for the same input.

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
}
