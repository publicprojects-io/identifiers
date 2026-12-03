// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SlovenskoPasReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "AB1234567";
        if (SlovenskoPas.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SlovenskoPas.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SlovenskoPasError error) => error switch
        {
                SlovenskoPasError.Characters => "This number contains characters that are not allowed.",
                SlovenskoPasError.Length => "This number has the wrong number of characters.",
                SlovenskoPasError.Checksum => "This number looks mistyped: its check digit does not match.",
                SlovenskoPasError.Date => "The date of birth in this number is not a real date.",
                SlovenskoPasError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SlovenskoPas.Validate("\u00a7B1234567");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SlovenskoPas id) => $"stored {id.Value.Length} characters";

        var id = SlovenskoPas.Parse("AB1234567");
        Assert.Equal("AB1234567", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("AB1234567", SlovenskoPas.Compact("AB1234567"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["AB1234567", "\u00a7B1234567", ""];
        var accepted = inputs.Where(SlovenskoPas.IsValid).ToArray();
        Assert.Equal(new[] { "AB1234567" }, accepted);

        var problems = inputs.Select(SlovenskoPas.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SlovenskoPasException>(() => SlovenskoPas.Parse("\u00a7B1234567"));
        Assert.Equal(SlovenskoPasError.Characters, thrown.Error);
        Assert.False(SlovenskoPas.TryParse("\u00a7B1234567", out _));
    }
}
