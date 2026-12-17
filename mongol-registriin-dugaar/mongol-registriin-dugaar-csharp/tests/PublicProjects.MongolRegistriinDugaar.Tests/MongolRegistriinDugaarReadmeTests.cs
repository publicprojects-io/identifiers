// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class MongolRegistriinDugaarReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "\u0423\u041190010112";
        if (MongolRegistriinDugaar.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(MongolRegistriinDugaar.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(MongolRegistriinDugaarError error) => error switch
        {
                MongolRegistriinDugaarError.Characters => "This number contains characters that are not allowed.",
                MongolRegistriinDugaarError.Length => "This number has the wrong number of characters.",
                MongolRegistriinDugaarError.Checksum => "This number looks mistyped: its check digit does not match.",
                MongolRegistriinDugaarError.Date => "The date of birth in this number is not a real date.",
                MongolRegistriinDugaarError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = MongolRegistriinDugaar.Validate("\u00a7\u041190010112");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(MongolRegistriinDugaar id) => $"stored {id.Value.Length} characters";

        var id = MongolRegistriinDugaar.Parse("\u0423\u041190010112");
        Assert.Equal("\u0423\u041190010112", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("\u0423\u041190010112", MongolRegistriinDugaar.Compact("\u0423\u041190010112"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["\u0423\u041190010112", "\u00a7\u041190010112", ""];
        var accepted = inputs.Where(MongolRegistriinDugaar.IsValid).ToArray();
        Assert.Equal(new[] { "\u0423\u041190010112" }, accepted);

        var problems = inputs.Select(MongolRegistriinDugaar.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<MongolRegistriinDugaarException>(() => MongolRegistriinDugaar.Parse("\u00a7\u041190010112"));
        Assert.Equal(MongolRegistriinDugaarError.Characters, thrown.Error);
        Assert.False(MongolRegistriinDugaar.TryParse("\u00a7\u041190010112", out _));
    }
}
