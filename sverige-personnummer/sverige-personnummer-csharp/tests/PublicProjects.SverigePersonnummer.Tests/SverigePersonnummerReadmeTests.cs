// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SverigePersonnummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "811218-9876";
        if (SverigePersonnummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SverigePersonnummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SverigePersonnummerError error) => error switch
        {
                SverigePersonnummerError.Characters => "This number contains characters that are not allowed.",
                SverigePersonnummerError.Length => "This number has the wrong number of characters.",
                SverigePersonnummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                SverigePersonnummerError.Date => "The date of birth in this number is not a real date.",
                SverigePersonnummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SverigePersonnummer.Validate("\u00a711218-9876");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SverigePersonnummer id) => $"stored {id.Value.Length} characters";

        var id = SverigePersonnummer.Parse("811218-9876");
        Assert.Equal("8112189876", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("8112189876", SverigePersonnummer.Compact("811218-9876"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["811218-9876", "\u00a711218-9876", ""];
        var accepted = inputs.Where(SverigePersonnummer.IsValid).ToArray();
        Assert.Equal(new[] { "811218-9876" }, accepted);

        var problems = inputs.Select(SverigePersonnummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SverigePersonnummerException>(() => SverigePersonnummer.Parse("\u00a711218-9876"));
        Assert.Equal(SverigePersonnummerError.Characters, thrown.Error);
        Assert.False(SverigePersonnummer.TryParse("\u00a711218-9876", out _));
    }
}
