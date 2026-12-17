// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SouthAfricaIdentityNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "8001015009087";
        if (SouthAfricaIdentityNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SouthAfricaIdentityNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SouthAfricaIdentityNumberError error) => error switch
        {
                SouthAfricaIdentityNumberError.Characters => "This number contains characters that are not allowed.",
                SouthAfricaIdentityNumberError.Length => "This number has the wrong number of characters.",
                SouthAfricaIdentityNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                SouthAfricaIdentityNumberError.Date => "The date of birth in this number is not a real date.",
                SouthAfricaIdentityNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SouthAfricaIdentityNumber.Validate("\u00a7001015009087");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SouthAfricaIdentityNumber id) => $"stored {id.Value.Length} characters";

        var id = SouthAfricaIdentityNumber.Parse("8001015009087");
        Assert.Equal("8001015009087", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("8001015009087", SouthAfricaIdentityNumber.Compact("8001015009087"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["8001015009087", "\u00a7001015009087", ""];
        var accepted = inputs.Where(SouthAfricaIdentityNumber.IsValid).ToArray();
        Assert.Equal(new[] { "8001015009087" }, accepted);

        var problems = inputs.Select(SouthAfricaIdentityNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SouthAfricaIdentityNumberException>(() => SouthAfricaIdentityNumber.Parse("\u00a7001015009087"));
        Assert.Equal(SouthAfricaIdentityNumberError.Characters, thrown.Error);
        Assert.False(SouthAfricaIdentityNumber.TryParse("\u00a7001015009087", out _));
    }
}
