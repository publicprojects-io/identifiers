// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class CymruRhifYGwasanaethIechydGwladolReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "943 476 5919";
        if (CymruRhifYGwasanaethIechydGwladol.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(CymruRhifYGwasanaethIechydGwladol.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(CymruRhifYGwasanaethIechydGwladolError error) => error switch
        {
                CymruRhifYGwasanaethIechydGwladolError.Characters => "This number contains characters that are not allowed.",
                CymruRhifYGwasanaethIechydGwladolError.Length => "This number has the wrong number of characters.",
                CymruRhifYGwasanaethIechydGwladolError.Checksum => "This number looks mistyped: its check digit does not match.",
                CymruRhifYGwasanaethIechydGwladolError.Date => "The date of birth in this number is not a real date.",
                CymruRhifYGwasanaethIechydGwladolError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = CymruRhifYGwasanaethIechydGwladol.Validate("\u00a743 476 5919");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(CymruRhifYGwasanaethIechydGwladol id) => $"stored {id.Value.Length} characters";

        var id = CymruRhifYGwasanaethIechydGwladol.Parse("943 476 5919");
        Assert.Equal("9434765919", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("9434765919", CymruRhifYGwasanaethIechydGwladol.Compact("943 476 5919"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["943 476 5919", "\u00a743 476 5919", ""];
        var accepted = inputs.Where(CymruRhifYGwasanaethIechydGwladol.IsValid).ToArray();
        Assert.Equal(new[] { "943 476 5919" }, accepted);

        var problems = inputs.Select(CymruRhifYGwasanaethIechydGwladol.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<CymruRhifYGwasanaethIechydGwladolException>(() => CymruRhifYGwasanaethIechydGwladol.Parse("\u00a743 476 5919"));
        Assert.Equal(CymruRhifYGwasanaethIechydGwladolError.Characters, thrown.Error);
        Assert.False(CymruRhifYGwasanaethIechydGwladol.TryParse("\u00a743 476 5919", out _));
    }
}
