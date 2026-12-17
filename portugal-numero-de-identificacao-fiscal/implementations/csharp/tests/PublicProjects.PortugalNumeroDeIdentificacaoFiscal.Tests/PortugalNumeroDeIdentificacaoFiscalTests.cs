using System;
using System.Linq;
using Xunit;
using E = PublicProjects.PortugalNumeroDeIdentificacaoFiscalError;
using Id = PublicProjects.PortugalNumeroDeIdentificacaoFiscal;

namespace PublicProjects.Tests;

public class PortugalNumeroDeIdentificacaoFiscalTests
{
    /// <summary>Every worked example in spec/index.md, with its documented result.</summary>
    public static readonly TheoryData<string, E?> Worked = new()
    {
        { "123456789", null },
        { "123456788", E.Checksum },
        { "12345678", E.Length },
        { "12345678x", E.Characters },
        { "200000080", null },
        { "200000020", null },
        { "123456780", E.Checksum },
        { "\u00a723456789", E.Characters },
    };

    /// <summary>The documented example is valid, and every constructor agrees with Validate.</summary>
    [Fact]
    public void ExampleIsValid()
    {
        Assert.Null(Id.Validate("123456789"));
        Assert.True(Id.IsValid("123456789"));
        var id = Id.Parse("123456789");
        Assert.Equal(Id.Compact("123456789"), id.Value);
        Assert.Equal("123456789", id.Value);
        Assert.Equal(id.Value, id.ToString());
        Assert.True(Id.TryParse("123456789", out var parsed));
        Assert.Equal(id, parsed);
        Assert.True(id == parsed);
        Assert.Equal(id.GetHashCode(), parsed.GetHashCode());
    }

    /// <summary>Every worked example in the spec gives the documented result.</summary>
    [Theory]
    [MemberData(nameof(Worked))]
    public void WorkedExamples(string value, E? expected)
    {
        Assert.Equal(expected, Id.Validate(value));
        Assert.Equal(expected is null, Id.IsValid(value));
        if (expected is { } error)
        {
            var thrown = Assert.Throws<PortugalNumeroDeIdentificacaoFiscalException>(() => Id.Parse(value));
            Assert.Equal(error, thrown.Error);
            Assert.False(Id.TryParse(value, out _));
        }
        else
        {
            Assert.Equal(Id.Compact(value), Id.Parse(value).Value);
        }
    }

    /// <summary>Compact is idempotent, and validating a value or its compact form agrees.</summary>
    [Theory]
    [MemberData(nameof(Worked))]
    public void CompactIsIdempotent(string value, E? expected)
    {
        var once = Id.Compact(value);
        Assert.Equal(once, Id.Compact(once));
        Assert.Equal(expected, Id.Validate(once));
    }

    /// <summary>Validation is total: no string throws, and null is rejected clearly.</summary>
    [Fact]
    public void NeverThrows()
    {
        var example = "123456789";
        var chars = example.EnumerateRunes().Select(r => r.ToString()).ToArray();
        for (var i = 0; i < chars.Length; i++)
        {
            foreach (var replacement in new[] { "\u00e9", "\u20ac", "\ud835\udfd8", "\u0000", "a", "Z", "-", " " })
            {
                var copy = (string[])chars.Clone();
                copy[i] = replacement;
                var value = string.Concat(copy);
                _ = Id.Validate(value);
                _ = Id.Compact(value);
            }
        }
        for (var i = 0; i + 1 < chars.Length; i++)
        {
            foreach (var replacement in new[] { "\u00e9", "\u00df", "\u00d1", "\ud835\udfd8" })
            {
                var value = string.Concat(chars[..i]) + replacement + string.Concat(chars[(i + 2)..]);
                _ = Id.Validate(value);
            }
        }
        for (var n = 0; n < 40; n++)
        {
            foreach (var c in new[] { "0", "9", "A", "\u00e9", "\u20ac", "\u00a7" })
            {
                _ = Id.Validate(string.Concat(Enumerable.Repeat(c, n)));
            }
        }
        Assert.Throws<ArgumentNullException>(() => Id.Validate(null!));
        Assert.Throws<ArgumentNullException>(() => Id.Compact(null!));
        Assert.Throws<ArgumentNullException>(() => Id.Parse(null!));
        Assert.False(Id.IsValid(null));
        Assert.False(Id.TryParse(null, out _));
    }

    /// <summary>Errors name the rule and never echo the input.</summary>
    [Fact]
    public void ErrorsDoNotEchoInput()
    {
        Assert.Equal(E.Characters, Id.Validate("\u00a723456789"));
        var thrown = Assert.Throws<PortugalNumeroDeIdentificacaoFiscalException>(() => Id.Parse("\u00a723456789"));
        Assert.Equal(E.Characters, thrown.Error);
        Assert.Equal(Id.Describe(E.Characters), thrown.Message);
        Assert.DoesNotContain("\u00a7", thrown.Message, StringComparison.Ordinal);
        Assert.Equal("the check digit or check letter does not match", Id.Describe(E.Checksum));
        Assert.Equal(new[] { E.Characters, E.Length, E.Checksum, E.Date, E.Structure }, Enum.GetValues<E>());
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    /// <summary>Checks ten and eleven map to zero.</summary>
    [Fact]
    public void ChecksTenAndElevenMapToZero()
    {
        Assert.Null(Id.Validate("123456789"));
        Assert.Null(Id.Validate("200000080"));
        Assert.Null(Id.Validate("200000020"));
        Assert.Equal(E.Checksum, Id.Validate("123456780"));
    }
}
