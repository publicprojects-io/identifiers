// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class AlKuwaytAlRaqmAlMadaniReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "290011501239";
        if (AlKuwaytAlRaqmAlMadani.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(AlKuwaytAlRaqmAlMadani.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(AlKuwaytAlRaqmAlMadaniError error) => error switch
        {
                AlKuwaytAlRaqmAlMadaniError.Characters => "This number contains characters that are not allowed.",
                AlKuwaytAlRaqmAlMadaniError.Length => "This number has the wrong number of characters.",
                AlKuwaytAlRaqmAlMadaniError.Checksum => "This number looks mistyped: its check digit does not match.",
                AlKuwaytAlRaqmAlMadaniError.Date => "The date of birth in this number is not a real date.",
                AlKuwaytAlRaqmAlMadaniError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = AlKuwaytAlRaqmAlMadani.Validate("\u00a790011501239");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(AlKuwaytAlRaqmAlMadani id) => $"stored {id.Value.Length} characters";

        var id = AlKuwaytAlRaqmAlMadani.Parse("290011501239");
        Assert.Equal("290011501239", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("290011501239", AlKuwaytAlRaqmAlMadani.Compact("290011501239"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["290011501239", "\u00a790011501239", ""];
        var accepted = inputs.Where(AlKuwaytAlRaqmAlMadani.IsValid).ToArray();
        Assert.Equal(new[] { "290011501239" }, accepted);

        var problems = inputs.Select(AlKuwaytAlRaqmAlMadani.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<AlKuwaytAlRaqmAlMadaniException>(() => AlKuwaytAlRaqmAlMadani.Parse("\u00a790011501239"));
        Assert.Equal(AlKuwaytAlRaqmAlMadaniError.Characters, thrown.Error);
        Assert.False(AlKuwaytAlRaqmAlMadani.TryParse("\u00a790011501239", out _));
    }
}
