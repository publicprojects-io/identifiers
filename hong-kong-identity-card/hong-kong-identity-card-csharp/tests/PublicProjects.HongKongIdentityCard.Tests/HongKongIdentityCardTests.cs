using System;
using System.Linq;
using Xunit;
using E = PublicProjects.HongKongIdentityCardError;
using Id = PublicProjects.HongKongIdentityCard;

namespace PublicProjects.Tests;

public class HongKongIdentityCardTests
{
    /// <summary>Every worked example in spec/index.md, with its documented result.</summary>
    public static readonly TheoryData<string, E?> Worked = new()
    {
        { "A123456(3)", null },
        { "A1234563", null },
        { "A123456(4)", E.Checksum },
        { "123456AB(3)", E.Structure },
        { "A12345(3)", E.Length },
        { "a123456(3)", E.Characters },
        { "AB123402(A)", null },
        { "A123404(0)", null },
        { "ABC12345(6)", E.Structure },
        { "A123456(B)", E.Structure },
        { "\u00a7123456(3)", E.Characters },
    };

    /// <summary>The documented example is valid, and every constructor agrees with Validate.</summary>
    [Fact]
    public void ExampleIsValid()
    {
        Assert.Null(Id.Validate("A123456(3)"));
        Assert.True(Id.IsValid("A123456(3)"));
        var id = Id.Parse("A123456(3)");
        Assert.Equal(Id.Compact("A123456(3)"), id.Value);
        Assert.Equal("A1234563", id.Value);
        Assert.Equal(id.Value, id.ToString());
        Assert.True(Id.TryParse("A123456(3)", out var parsed));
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
            var thrown = Assert.Throws<HongKongIdentityCardException>(() => Id.Parse(value));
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
        var example = "A123456(3)";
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
        Assert.Equal(E.Characters, Id.Validate("\u00a7123456(3)"));
        var thrown = Assert.Throws<HongKongIdentityCardException>(() => Id.Parse("\u00a7123456(3)"));
        Assert.Equal(E.Characters, thrown.Error);
        Assert.Equal(Id.Describe(E.Characters), thrown.Message);
        Assert.DoesNotContain("\u00a7", thrown.Message, StringComparison.Ordinal);
        Assert.Equal("the check digit or check letter does not match", Id.Describe(E.Checksum));
        Assert.Equal(new[] { E.Characters, E.Length, E.Checksum, E.Date, E.Structure }, Enum.GetValues<E>());
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    /// <summary>Checks one and two letter prefixes.</summary>
    [Fact]
    public void ChecksOneAndTwoLetterPrefixes()
    {
        Assert.Null(Id.Validate("A123456(3)"));
        Assert.Null(Id.Validate("AB123402(A)"));
        Assert.Null(Id.Validate("A123404(0)"));
        Assert.Equal(E.Structure, Id.Validate("ABC12345(6)"));
        Assert.Equal(E.Structure, Id.Validate("A123456(B)"));
        Assert.Equal(E.Checksum, Id.Validate("A123456(4)"));
    }
}
