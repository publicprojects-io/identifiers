// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class NederlandPaspoortNummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "SPECI2014";
        if (NederlandPaspoortNummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(NederlandPaspoortNummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(NederlandPaspoortNummerError error) => error switch
        {
                NederlandPaspoortNummerError.Characters => "This number contains characters that are not allowed.",
                NederlandPaspoortNummerError.Length => "This number has the wrong number of characters.",
                NederlandPaspoortNummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                NederlandPaspoortNummerError.Date => "The date of birth in this number is not a real date.",
                NederlandPaspoortNummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = NederlandPaspoortNummer.Validate("\u00a7PECI2014");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(NederlandPaspoortNummer id) => $"stored {id.Value.Length} characters";

        var id = NederlandPaspoortNummer.Parse("SPECI2014");
        Assert.Equal("SPECI2014", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("SPECI2014", NederlandPaspoortNummer.Compact("SPECI2014"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["SPECI2014", "\u00a7PECI2014", ""];
        var accepted = inputs.Where(NederlandPaspoortNummer.IsValid).ToArray();
        Assert.Equal(new[] { "SPECI2014" }, accepted);

        var problems = inputs.Select(NederlandPaspoortNummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<NederlandPaspoortNummerException>(() => NederlandPaspoortNummer.Parse("\u00a7PECI2014"));
        Assert.Equal(NederlandPaspoortNummerError.Characters, thrown.Error);
        Assert.False(NederlandPaspoortNummer.TryParse("\u00a7PECI2014", out _));
    }
}
