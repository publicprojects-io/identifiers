using System;
using System.Linq;
using Xunit;
using E = PublicProjects.UnitedStatesSocialSecurityNumberError;
using Id = PublicProjects.UnitedStatesSocialSecurityNumber;

namespace PublicProjects.Tests;

public class UnitedStatesSocialSecurityNumberTests
{
    /// <summary>Every worked example in spec/index.md, with its documented result.</summary>
    public static readonly TheoryData<string, E?> Worked = new()
    {
        { "123-45-6789", null },
        { "899-99-9999", null },
        { "000-12-3456", E.Structure },
        { "666-12-3456", E.Structure },
        { "900-12-3456", E.Structure },
        { "123-00-6789", E.Structure },
        { "123-45-0000", E.Structure },
        { "123-45-678", E.Length },
        { "123-45-678x", E.Characters },
        { "000-45-6789", E.Structure },
        { "666-45-6789", E.Structure },
        { "900-45-6789", E.Structure },
        { "\u00a723-45-6789", E.Characters },
    };

    /// <summary>The documented example is valid, and every constructor agrees with Validate.</summary>
    [Fact]
    public void ExampleIsValid()
    {
        Assert.Null(Id.Validate("123-45-6789"));
        Assert.True(Id.IsValid("123-45-6789"));
        var id = Id.Parse("123-45-6789");
        Assert.Equal(Id.Compact("123-45-6789"), id.Value);
        Assert.Equal("123456789", id.Value);
        Assert.Equal(id.Value, id.ToString());
        Assert.True(Id.TryParse("123-45-6789", out var parsed));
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
            var thrown = Assert.Throws<UnitedStatesSocialSecurityNumberException>(() => Id.Parse(value));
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
        var example = "123-45-6789";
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
        Assert.Equal(E.Characters, Id.Validate("\u00a723-45-6789"));
        var thrown = Assert.Throws<UnitedStatesSocialSecurityNumberException>(() => Id.Parse("\u00a723-45-6789"));
        Assert.Equal(E.Characters, thrown.Error);
        Assert.Equal(Id.Describe(E.Characters), thrown.Message);
        Assert.DoesNotContain("\u00a7", thrown.Message, StringComparison.Ordinal);
        Assert.Equal("the check digit or check letter does not match", Id.Describe(E.Checksum));
        Assert.Equal(new[] { E.Characters, E.Length, E.Checksum, E.Date, E.Structure }, Enum.GetValues<E>());
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    /// <summary>Checks excluded area group and serial.</summary>
    [Fact]
    public void ChecksExcludedAreaGroupAndSerial()
    {
        Assert.Null(Id.Validate("123-45-6789"));
        Assert.Equal(E.Structure, Id.Validate("000-45-6789"));
        Assert.Equal(E.Structure, Id.Validate("666-45-6789"));
        Assert.Equal(E.Structure, Id.Validate("900-45-6789"));
        Assert.Equal(E.Structure, Id.Validate("123-00-6789"));
        Assert.Equal(E.Structure, Id.Validate("123-45-0000"));
    }
}
