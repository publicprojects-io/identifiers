// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class NorgeFodselsnummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "01010750160";
        if (NorgeFodselsnummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(NorgeFodselsnummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(NorgeFodselsnummerError error) => error switch
        {
                NorgeFodselsnummerError.Characters => "This number contains characters that are not allowed.",
                NorgeFodselsnummerError.Length => "This number has the wrong number of characters.",
                NorgeFodselsnummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                NorgeFodselsnummerError.Date => "The date of birth in this number is not a real date.",
                NorgeFodselsnummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = NorgeFodselsnummer.Validate("\u00a71010750160");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(NorgeFodselsnummer id) => $"stored {id.Value.Length} characters";

        var id = NorgeFodselsnummer.Parse("01010750160");
        Assert.Equal("01010750160", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("01010750160", NorgeFodselsnummer.Compact("01010750160"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["01010750160", "\u00a71010750160", ""];
        var accepted = inputs.Where(NorgeFodselsnummer.IsValid).ToArray();
        Assert.Equal(new[] { "01010750160" }, accepted);

        var problems = inputs.Select(NorgeFodselsnummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<NorgeFodselsnummerException>(() => NorgeFodselsnummer.Parse("\u00a71010750160"));
        Assert.Equal(NorgeFodselsnummerError.Characters, thrown.Error);
        Assert.False(NorgeFodselsnummer.TryParse("\u00a71010750160", out _));
    }
}
