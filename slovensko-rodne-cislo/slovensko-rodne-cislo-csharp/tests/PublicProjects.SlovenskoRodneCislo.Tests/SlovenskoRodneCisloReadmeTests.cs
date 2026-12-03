// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SlovenskoRodneCisloReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "736028/5163";
        if (SlovenskoRodneCislo.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SlovenskoRodneCislo.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SlovenskoRodneCisloError error) => error switch
        {
                SlovenskoRodneCisloError.Characters => "This number contains characters that are not allowed.",
                SlovenskoRodneCisloError.Length => "This number has the wrong number of characters.",
                SlovenskoRodneCisloError.Checksum => "This number looks mistyped: its check digit does not match.",
                SlovenskoRodneCisloError.Date => "The date of birth in this number is not a real date.",
                SlovenskoRodneCisloError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SlovenskoRodneCislo.Validate("\u00a736028/5163");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SlovenskoRodneCislo id) => $"stored {id.Value.Length} characters";

        var id = SlovenskoRodneCislo.Parse("736028/5163");
        Assert.Equal("7360285163", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("7360285163", SlovenskoRodneCislo.Compact("736028/5163"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["736028/5163", "\u00a736028/5163", ""];
        var accepted = inputs.Where(SlovenskoRodneCislo.IsValid).ToArray();
        Assert.Equal(new[] { "736028/5163" }, accepted);

        var problems = inputs.Select(SlovenskoRodneCislo.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SlovenskoRodneCisloException>(() => SlovenskoRodneCislo.Parse("\u00a736028/5163"));
        Assert.Equal(SlovenskoRodneCisloError.Characters, thrown.Error);
        Assert.False(SlovenskoRodneCislo.TryParse("\u00a736028/5163", out _));
    }
}
