// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class HangukJuminDeungnokBeonhoReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "800101-1234567";
        if (HangukJuminDeungnokBeonho.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(HangukJuminDeungnokBeonho.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(HangukJuminDeungnokBeonhoError error) => error switch
        {
                HangukJuminDeungnokBeonhoError.Characters => "This number contains characters that are not allowed.",
                HangukJuminDeungnokBeonhoError.Length => "This number has the wrong number of characters.",
                HangukJuminDeungnokBeonhoError.Checksum => "This number looks mistyped: its check digit does not match.",
                HangukJuminDeungnokBeonhoError.Date => "The date of birth in this number is not a real date.",
                HangukJuminDeungnokBeonhoError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = HangukJuminDeungnokBeonho.Validate("\u00a700101-1234567");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(HangukJuminDeungnokBeonho id) => $"stored {id.Value.Length} characters";

        var id = HangukJuminDeungnokBeonho.Parse("800101-1234567");
        Assert.Equal("8001011234567", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("8001011234567", HangukJuminDeungnokBeonho.Compact("800101-1234567"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["800101-1234567", "\u00a700101-1234567", ""];
        var accepted = inputs.Where(HangukJuminDeungnokBeonho.IsValid).ToArray();
        Assert.Equal(new[] { "800101-1234567" }, accepted);

        var problems = inputs.Select(HangukJuminDeungnokBeonho.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<HangukJuminDeungnokBeonhoException>(() => HangukJuminDeungnokBeonho.Parse("\u00a700101-1234567"));
        Assert.Equal(HangukJuminDeungnokBeonhoError.Characters, thrown.Error);
        Assert.False(HangukJuminDeungnokBeonho.TryParse("\u00a700101-1234567", out _));
    }
}
