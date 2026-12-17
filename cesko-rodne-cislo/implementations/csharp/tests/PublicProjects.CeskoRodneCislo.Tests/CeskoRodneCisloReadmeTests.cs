// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class CeskoRodneCisloReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "736028/5163";
        if (CeskoRodneCislo.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(CeskoRodneCislo.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(CeskoRodneCisloError error) => error switch
        {
                CeskoRodneCisloError.Characters => "This number contains characters that are not allowed.",
                CeskoRodneCisloError.Length => "This number has the wrong number of characters.",
                CeskoRodneCisloError.Checksum => "This number looks mistyped: its check digit does not match.",
                CeskoRodneCisloError.Date => "The date of birth in this number is not a real date.",
                CeskoRodneCisloError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = CeskoRodneCislo.Validate("\u00a736028/5163");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(CeskoRodneCislo id) => $"stored {id.Value.Length} characters";

        var id = CeskoRodneCislo.Parse("736028/5163");
        Assert.Equal("7360285163", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("7360285163", CeskoRodneCislo.Compact("736028/5163"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["736028/5163", "\u00a736028/5163", ""];
        var accepted = inputs.Where(CeskoRodneCislo.IsValid).ToArray();
        Assert.Equal(new[] { "736028/5163" }, accepted);

        var problems = inputs.Select(CeskoRodneCislo.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<CeskoRodneCisloException>(() => CeskoRodneCislo.Parse("\u00a736028/5163"));
        Assert.Equal(CeskoRodneCisloError.Characters, thrown.Error);
        Assert.False(CeskoRodneCislo.TryParse("\u00a736028/5163", out _));
    }
}
