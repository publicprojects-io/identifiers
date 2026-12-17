// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class LatvijaPersonasKodsReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "161175-19997";
        if (LatvijaPersonasKods.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(LatvijaPersonasKods.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(LatvijaPersonasKodsError error) => error switch
        {
                LatvijaPersonasKodsError.Characters => "This number contains characters that are not allowed.",
                LatvijaPersonasKodsError.Length => "This number has the wrong number of characters.",
                LatvijaPersonasKodsError.Checksum => "This number looks mistyped: its check digit does not match.",
                LatvijaPersonasKodsError.Date => "The date of birth in this number is not a real date.",
                LatvijaPersonasKodsError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = LatvijaPersonasKods.Validate("\u00a761175-19997");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(LatvijaPersonasKods id) => $"stored {id.Value.Length} characters";

        var id = LatvijaPersonasKods.Parse("161175-19997");
        Assert.Equal("16117519997", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("16117519997", LatvijaPersonasKods.Compact("161175-19997"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["161175-19997", "\u00a761175-19997", ""];
        var accepted = inputs.Where(LatvijaPersonasKods.IsValid).ToArray();
        Assert.Equal(new[] { "161175-19997" }, accepted);

        var problems = inputs.Select(LatvijaPersonasKods.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<LatvijaPersonasKodsException>(() => LatvijaPersonasKods.Parse("\u00a761175-19997"));
        Assert.Equal(LatvijaPersonasKodsError.Characters, thrown.Error);
        Assert.False(LatvijaPersonasKods.TryParse("\u00a761175-19997", out _));
    }
}
