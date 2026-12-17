// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class NederlandBurgerserviceNummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "111222333";
        if (NederlandBurgerserviceNummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(NederlandBurgerserviceNummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(NederlandBurgerserviceNummerError error) => error switch
        {
                NederlandBurgerserviceNummerError.Characters => "This number contains characters that are not allowed.",
                NederlandBurgerserviceNummerError.Length => "This number has the wrong number of characters.",
                NederlandBurgerserviceNummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                NederlandBurgerserviceNummerError.Date => "The date of birth in this number is not a real date.",
                NederlandBurgerserviceNummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = NederlandBurgerserviceNummer.Validate("\u00a711222333");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(NederlandBurgerserviceNummer id) => $"stored {id.Value.Length} characters";

        var id = NederlandBurgerserviceNummer.Parse("111222333");
        Assert.Equal("111222333", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("111222333", NederlandBurgerserviceNummer.Compact("111222333"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["111222333", "\u00a711222333", ""];
        var accepted = inputs.Where(NederlandBurgerserviceNummer.IsValid).ToArray();
        Assert.Equal(new[] { "111222333" }, accepted);

        var problems = inputs.Select(NederlandBurgerserviceNummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<NederlandBurgerserviceNummerException>(() => NederlandBurgerserviceNummer.Parse("\u00a711222333"));
        Assert.Equal(NederlandBurgerserviceNummerError.Characters, thrown.Error);
        Assert.False(NederlandBurgerserviceNummer.TryParse("\u00a711222333", out _));
    }
}
