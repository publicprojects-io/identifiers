// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class HongKongIdentityCardReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "A123456(3)";
        if (HongKongIdentityCard.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(HongKongIdentityCard.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(HongKongIdentityCardError error) => error switch
        {
                HongKongIdentityCardError.Characters => "This number contains characters that are not allowed.",
                HongKongIdentityCardError.Length => "This number has the wrong number of characters.",
                HongKongIdentityCardError.Checksum => "This number looks mistyped: its check digit does not match.",
                HongKongIdentityCardError.Date => "The date of birth in this number is not a real date.",
                HongKongIdentityCardError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = HongKongIdentityCard.Validate("\u00a7123456(3)");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(HongKongIdentityCard id) => $"stored {id.Value.Length} characters";

        var id = HongKongIdentityCard.Parse("A123456(3)");
        Assert.Equal("A1234563", id.Value);
        Assert.Equal("stored 8 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("A1234563", HongKongIdentityCard.Compact("A123456(3)"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["A123456(3)", "\u00a7123456(3)", ""];
        var accepted = inputs.Where(HongKongIdentityCard.IsValid).ToArray();
        Assert.Equal(new[] { "A123456(3)" }, accepted);

        var problems = inputs.Select(HongKongIdentityCard.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<HongKongIdentityCardException>(() => HongKongIdentityCard.Parse("\u00a7123456(3)"));
        Assert.Equal(HongKongIdentityCardError.Characters, thrown.Error);
        Assert.False(HongKongIdentityCard.TryParse("\u00a7123456(3)", out _));
    }
}
