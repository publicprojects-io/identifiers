// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SakartveloPiradiNomeriReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "01001012345";
        if (SakartveloPiradiNomeri.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SakartveloPiradiNomeri.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SakartveloPiradiNomeriError error) => error switch
        {
                SakartveloPiradiNomeriError.Characters => "This number contains characters that are not allowed.",
                SakartveloPiradiNomeriError.Length => "This number has the wrong number of characters.",
                SakartveloPiradiNomeriError.Checksum => "This number looks mistyped: its check digit does not match.",
                SakartveloPiradiNomeriError.Date => "The date of birth in this number is not a real date.",
                SakartveloPiradiNomeriError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SakartveloPiradiNomeri.Validate("\u00a71001012345");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SakartveloPiradiNomeri id) => $"stored {id.Value.Length} characters";

        var id = SakartveloPiradiNomeri.Parse("01001012345");
        Assert.Equal("01001012345", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("01001012345", SakartveloPiradiNomeri.Compact("01001012345"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["01001012345", "\u00a71001012345", ""];
        var accepted = inputs.Where(SakartveloPiradiNomeri.IsValid).ToArray();
        Assert.Equal(new[] { "01001012345" }, accepted);

        var problems = inputs.Select(SakartveloPiradiNomeri.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SakartveloPiradiNomeriException>(() => SakartveloPiradiNomeri.Parse("\u00a71001012345"));
        Assert.Equal(SakartveloPiradiNomeriError.Characters, thrown.Error);
        Assert.False(SakartveloPiradiNomeri.TryParse("\u00a71001012345", out _));
    }
}
