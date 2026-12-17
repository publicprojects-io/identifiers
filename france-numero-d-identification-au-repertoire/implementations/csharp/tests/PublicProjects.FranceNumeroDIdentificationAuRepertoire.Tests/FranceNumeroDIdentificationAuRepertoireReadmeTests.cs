// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class FranceNumeroDIdentificationAuRepertoireReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "2 55 08 14 168 025 38";
        if (FranceNumeroDIdentificationAuRepertoire.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(FranceNumeroDIdentificationAuRepertoire.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(FranceNumeroDIdentificationAuRepertoireError error) => error switch
        {
                FranceNumeroDIdentificationAuRepertoireError.Characters => "This number contains characters that are not allowed.",
                FranceNumeroDIdentificationAuRepertoireError.Length => "This number has the wrong number of characters.",
                FranceNumeroDIdentificationAuRepertoireError.Checksum => "This number looks mistyped: its check digit does not match.",
                FranceNumeroDIdentificationAuRepertoireError.Date => "The date of birth in this number is not a real date.",
                FranceNumeroDIdentificationAuRepertoireError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = FranceNumeroDIdentificationAuRepertoire.Validate("\u00a7 55 08 14 168 025 38");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(FranceNumeroDIdentificationAuRepertoire id) => $"stored {id.Value.Length} characters";

        var id = FranceNumeroDIdentificationAuRepertoire.Parse("2 55 08 14 168 025 38");
        Assert.Equal("255081416802538", id.Value);
        Assert.Equal("stored 15 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("255081416802538", FranceNumeroDIdentificationAuRepertoire.Compact("2 55 08 14 168 025 38"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["2 55 08 14 168 025 38", "\u00a7 55 08 14 168 025 38", ""];
        var accepted = inputs.Where(FranceNumeroDIdentificationAuRepertoire.IsValid).ToArray();
        Assert.Equal(new[] { "2 55 08 14 168 025 38" }, accepted);

        var problems = inputs.Select(FranceNumeroDIdentificationAuRepertoire.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<FranceNumeroDIdentificationAuRepertoireException>(() => FranceNumeroDIdentificationAuRepertoire.Parse("\u00a7 55 08 14 168 025 38"));
        Assert.Equal(FranceNumeroDIdentificationAuRepertoireError.Characters, thrown.Error);
        Assert.False(FranceNumeroDIdentificationAuRepertoire.TryParse("\u00a7 55 08 14 168 025 38", out _));
    }
}
