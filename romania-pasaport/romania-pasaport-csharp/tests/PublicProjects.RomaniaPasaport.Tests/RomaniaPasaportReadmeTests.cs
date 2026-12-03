// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class RomaniaPasaportReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "AB123456";
        if (RomaniaPasaport.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(RomaniaPasaport.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(RomaniaPasaportError error) => error switch
        {
                RomaniaPasaportError.Characters => "This number contains characters that are not allowed.",
                RomaniaPasaportError.Length => "This number has the wrong number of characters.",
                RomaniaPasaportError.Checksum => "This number looks mistyped: its check digit does not match.",
                RomaniaPasaportError.Date => "The date of birth in this number is not a real date.",
                RomaniaPasaportError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = RomaniaPasaport.Validate("\u00a7B123456");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(RomaniaPasaport id) => $"stored {id.Value.Length} characters";

        var id = RomaniaPasaport.Parse("AB123456");
        Assert.Equal("AB123456", id.Value);
        Assert.Equal("stored 8 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("AB123456", RomaniaPasaport.Compact("AB123456"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["AB123456", "\u00a7B123456", ""];
        var accepted = inputs.Where(RomaniaPasaport.IsValid).ToArray();
        Assert.Equal(new[] { "AB123456" }, accepted);

        var problems = inputs.Select(RomaniaPasaport.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<RomaniaPasaportException>(() => RomaniaPasaport.Parse("\u00a7B123456"));
        Assert.Equal(RomaniaPasaportError.Characters, thrown.Error);
        Assert.False(RomaniaPasaport.TryParse("\u00a7B123456", out _));
    }
}
