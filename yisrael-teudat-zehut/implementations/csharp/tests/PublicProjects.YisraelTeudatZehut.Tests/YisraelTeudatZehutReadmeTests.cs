// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class YisraelTeudatZehutReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "000000018";
        if (YisraelTeudatZehut.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(YisraelTeudatZehut.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(YisraelTeudatZehutError error) => error switch
        {
                YisraelTeudatZehutError.Characters => "This number contains characters that are not allowed.",
                YisraelTeudatZehutError.Length => "This number has the wrong number of characters.",
                YisraelTeudatZehutError.Checksum => "This number looks mistyped: its check digit does not match.",
                YisraelTeudatZehutError.Date => "The date of birth in this number is not a real date.",
                YisraelTeudatZehutError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = YisraelTeudatZehut.Validate("\u00a700000018");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(YisraelTeudatZehut id) => $"stored {id.Value.Length} characters";

        var id = YisraelTeudatZehut.Parse("000000018");
        Assert.Equal("000000018", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("000000018", YisraelTeudatZehut.Compact("000000018"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["000000018", "\u00a700000018", ""];
        var accepted = inputs.Where(YisraelTeudatZehut.IsValid).ToArray();
        Assert.Equal(new[] { "000000018" }, accepted);

        var problems = inputs.Select(YisraelTeudatZehut.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<YisraelTeudatZehutException>(() => YisraelTeudatZehut.Parse("\u00a700000018"));
        Assert.Equal(YisraelTeudatZehutError.Characters, thrown.Error);
        Assert.False(YisraelTeudatZehut.TryParse("\u00a700000018", out _));
    }
}
