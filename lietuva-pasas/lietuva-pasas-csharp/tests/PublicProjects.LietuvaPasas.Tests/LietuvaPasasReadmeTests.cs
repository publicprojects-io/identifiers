// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class LietuvaPasasReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "12345678";
        if (LietuvaPasas.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(LietuvaPasas.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(LietuvaPasasError error) => error switch
        {
                LietuvaPasasError.Characters => "This number contains characters that are not allowed.",
                LietuvaPasasError.Length => "This number has the wrong number of characters.",
                LietuvaPasasError.Checksum => "This number looks mistyped: its check digit does not match.",
                LietuvaPasasError.Date => "The date of birth in this number is not a real date.",
                LietuvaPasasError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = LietuvaPasas.Validate("\u00a72345678");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(LietuvaPasas id) => $"stored {id.Value.Length} characters";

        var id = LietuvaPasas.Parse("12345678");
        Assert.Equal("12345678", id.Value);
        Assert.Equal("stored 8 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("12345678", LietuvaPasas.Compact("12345678"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["12345678", "\u00a72345678", ""];
        var accepted = inputs.Where(LietuvaPasas.IsValid).ToArray();
        Assert.Equal(new[] { "12345678" }, accepted);

        var problems = inputs.Select(LietuvaPasas.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<LietuvaPasasException>(() => LietuvaPasas.Parse("\u00a72345678"));
        Assert.Equal(LietuvaPasasError.Characters, thrown.Error);
        Assert.False(LietuvaPasas.TryParse("\u00a72345678", out _));
    }
}
