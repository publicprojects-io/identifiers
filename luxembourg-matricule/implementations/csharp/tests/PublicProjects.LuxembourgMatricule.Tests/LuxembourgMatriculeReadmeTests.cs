// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class LuxembourgMatriculeReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1893 1201 05732";
        if (LuxembourgMatricule.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(LuxembourgMatricule.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(LuxembourgMatriculeError error) => error switch
        {
                LuxembourgMatriculeError.Characters => "This number contains characters that are not allowed.",
                LuxembourgMatriculeError.Length => "This number has the wrong number of characters.",
                LuxembourgMatriculeError.Checksum => "This number looks mistyped: its check digit does not match.",
                LuxembourgMatriculeError.Date => "The date of birth in this number is not a real date.",
                LuxembourgMatriculeError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = LuxembourgMatricule.Validate("\u00a7893 1201 05732");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(LuxembourgMatricule id) => $"stored {id.Value.Length} characters";

        var id = LuxembourgMatricule.Parse("1893 1201 05732");
        Assert.Equal("1893120105732", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1893120105732", LuxembourgMatricule.Compact("1893 1201 05732"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1893 1201 05732", "\u00a7893 1201 05732", ""];
        var accepted = inputs.Where(LuxembourgMatricule.IsValid).ToArray();
        Assert.Equal(new[] { "1893 1201 05732" }, accepted);

        var problems = inputs.Select(LuxembourgMatricule.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<LuxembourgMatriculeException>(() => LuxembourgMatricule.Parse("\u00a7893 1201 05732"));
        Assert.Equal(LuxembourgMatriculeError.Characters, thrown.Error);
        Assert.False(LuxembourgMatricule.TryParse("\u00a7893 1201 05732", out _));
    }
}
