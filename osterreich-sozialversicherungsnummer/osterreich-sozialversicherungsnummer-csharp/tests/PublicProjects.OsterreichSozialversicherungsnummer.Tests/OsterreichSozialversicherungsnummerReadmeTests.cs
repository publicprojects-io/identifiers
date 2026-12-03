// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class OsterreichSozialversicherungsnummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1237 010180";
        if (OsterreichSozialversicherungsnummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(OsterreichSozialversicherungsnummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(OsterreichSozialversicherungsnummerError error) => error switch
        {
                OsterreichSozialversicherungsnummerError.Characters => "This number contains characters that are not allowed.",
                OsterreichSozialversicherungsnummerError.Length => "This number has the wrong number of characters.",
                OsterreichSozialversicherungsnummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                OsterreichSozialversicherungsnummerError.Date => "The date of birth in this number is not a real date.",
                OsterreichSozialversicherungsnummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = OsterreichSozialversicherungsnummer.Validate("\u00a7237 010180");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(OsterreichSozialversicherungsnummer id) => $"stored {id.Value.Length} characters";

        var id = OsterreichSozialversicherungsnummer.Parse("1237 010180");
        Assert.Equal("1237010180", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1237010180", OsterreichSozialversicherungsnummer.Compact("1237 010180"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1237 010180", "\u00a7237 010180", ""];
        var accepted = inputs.Where(OsterreichSozialversicherungsnummer.IsValid).ToArray();
        Assert.Equal(new[] { "1237 010180" }, accepted);

        var problems = inputs.Select(OsterreichSozialversicherungsnummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<OsterreichSozialversicherungsnummerException>(() => OsterreichSozialversicherungsnummer.Parse("\u00a7237 010180"));
        Assert.Equal(OsterreichSozialversicherungsnummerError.Characters, thrown.Error);
        Assert.False(OsterreichSozialversicherungsnummer.TryParse("\u00a7237 010180", out _));
    }
}
