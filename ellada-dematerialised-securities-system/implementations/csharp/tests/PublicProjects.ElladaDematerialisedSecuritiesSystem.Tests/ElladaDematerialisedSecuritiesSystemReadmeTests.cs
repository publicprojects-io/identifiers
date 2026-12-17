// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class ElladaDematerialisedSecuritiesSystemReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1234567890";
        if (ElladaDematerialisedSecuritiesSystem.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(ElladaDematerialisedSecuritiesSystem.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(ElladaDematerialisedSecuritiesSystemError error) => error switch
        {
                ElladaDematerialisedSecuritiesSystemError.Characters => "This number contains characters that are not allowed.",
                ElladaDematerialisedSecuritiesSystemError.Length => "This number has the wrong number of characters.",
                ElladaDematerialisedSecuritiesSystemError.Checksum => "This number looks mistyped: its check digit does not match.",
                ElladaDematerialisedSecuritiesSystemError.Date => "The date of birth in this number is not a real date.",
                ElladaDematerialisedSecuritiesSystemError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = ElladaDematerialisedSecuritiesSystem.Validate("\u00a7234567890");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(ElladaDematerialisedSecuritiesSystem id) => $"stored {id.Value.Length} characters";

        var id = ElladaDematerialisedSecuritiesSystem.Parse("1234567890");
        Assert.Equal("1234567890", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1234567890", ElladaDematerialisedSecuritiesSystem.Compact("1234567890"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1234567890", "\u00a7234567890", ""];
        var accepted = inputs.Where(ElladaDematerialisedSecuritiesSystem.IsValid).ToArray();
        Assert.Equal(new[] { "1234567890" }, accepted);

        var problems = inputs.Select(ElladaDematerialisedSecuritiesSystem.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<ElladaDematerialisedSecuritiesSystemException>(() => ElladaDematerialisedSecuritiesSystem.Parse("\u00a7234567890"));
        Assert.Equal(ElladaDematerialisedSecuritiesSystemError.Characters, thrown.Error);
        Assert.False(ElladaDematerialisedSecuritiesSystem.TryParse("\u00a7234567890", out _));
    }
}
