using System;
using System.Linq;
using Xunit;
using E = PublicProjects.BelgiqueNumeroDeRegistreNationalError;
using Id = PublicProjects.BelgiqueNumeroDeRegistreNational;

namespace PublicProjects.Tests;

public class BelgiqueNumeroDeRegistreNationalTests
{
    /// <summary>Every worked example in spec/index.md, with its documented result.</summary>
    public static readonly TheoryData<string, E?> Worked = new()
    {
        { "85.07.30-033.28", null },
        { "85.07.30-033.29", E.Checksum },
        { "85.19.30-033.28", E.Date },
        { "85.07.32-033.28", E.Date },
        { "85.07.30-000.28", E.Structure },
        { "85.07.30-033.2", E.Length },
        { "85.07.30-033.2x", E.Characters },
        { "20.01.01-001.37", null },
        { "00.01.01-001.05", null },
        { "85.27.30-033.71", null },
        { "85.47.30-033.17", null },
        { "85.00.00-001.38", null },
        { "85.13.01-001.00", E.Date },
        { "85.07.30-000.61", E.Structure },
        { "\u00a75.07.30-033.28", E.Characters },
    };

    /// <summary>The documented example is valid, and every constructor agrees with Validate.</summary>
    [Fact]
    public void ExampleIsValid()
    {
        Assert.Null(Id.Validate("85.07.30-033.28"));
        Assert.True(Id.IsValid("85.07.30-033.28"));
        var id = Id.Parse("85.07.30-033.28");
        Assert.Equal(Id.Compact("85.07.30-033.28"), id.Value);
        Assert.Equal("85073003328", id.Value);
        Assert.Equal(id.Value, id.ToString());
        Assert.True(Id.TryParse("85.07.30-033.28", out var parsed));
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
            var thrown = Assert.Throws<BelgiqueNumeroDeRegistreNationalException>(() => Id.Parse(value));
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
        var example = "85.07.30-033.28";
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
        Assert.Equal(E.Characters, Id.Validate("\u00a75.07.30-033.28"));
        var thrown = Assert.Throws<BelgiqueNumeroDeRegistreNationalException>(() => Id.Parse("\u00a75.07.30-033.28"));
        Assert.Equal(E.Characters, thrown.Error);
        Assert.Equal(Id.Describe(E.Characters), thrown.Message);
        Assert.DoesNotContain("\u00a7", thrown.Message, StringComparison.Ordinal);
        Assert.Equal("the check digit or check letter does not match", Id.Describe(E.Checksum));
        Assert.Equal(new[] { E.Characters, E.Length, E.Checksum, E.Date, E.Structure }, Enum.GetValues<E>());
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    /// <summary>Covers worked cases.</summary>
    [Fact]
    public void CoversWorkedCases()
    {
        Assert.Null(Id.Validate("20.01.01-001.37"));
    }

    /// <summary>Checks century bis months and serial.</summary>
    [Fact]
    public void ChecksCenturyBisMonthsAndSerial()
    {
        Assert.Null(Id.Validate("00.01.01-001.05"));
        Assert.Null(Id.Validate("85.27.30-033.71"));
        Assert.Null(Id.Validate("85.47.30-033.17"));
        Assert.Null(Id.Validate("85.00.00-001.38"));
        Assert.Equal(E.Date, Id.Validate("85.13.01-001.00"));
        Assert.Equal(E.Structure, Id.Validate("85.07.30-000.61"));
        Assert.Equal(E.Checksum, Id.Validate("85.07.30-033.29"));
    }
}
