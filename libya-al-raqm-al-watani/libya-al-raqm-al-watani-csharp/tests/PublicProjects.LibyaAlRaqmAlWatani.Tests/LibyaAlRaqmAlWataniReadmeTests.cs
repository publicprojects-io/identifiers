// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class LibyaAlRaqmAlWataniReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "119800012345";
        if (LibyaAlRaqmAlWatani.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(LibyaAlRaqmAlWatani.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(LibyaAlRaqmAlWataniError error) => error switch
        {
                LibyaAlRaqmAlWataniError.Characters => "This number contains characters that are not allowed.",
                LibyaAlRaqmAlWataniError.Length => "This number has the wrong number of characters.",
                LibyaAlRaqmAlWataniError.Checksum => "This number looks mistyped: its check digit does not match.",
                LibyaAlRaqmAlWataniError.Date => "The date of birth in this number is not a real date.",
                LibyaAlRaqmAlWataniError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = LibyaAlRaqmAlWatani.Validate("\u00a719800012345");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(LibyaAlRaqmAlWatani id) => $"stored {id.Value.Length} characters";

        var id = LibyaAlRaqmAlWatani.Parse("119800012345");
        Assert.Equal("119800012345", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("119800012345", LibyaAlRaqmAlWatani.Compact("119800012345"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["119800012345", "\u00a719800012345", ""];
        var accepted = inputs.Where(LibyaAlRaqmAlWatani.IsValid).ToArray();
        Assert.Equal(new[] { "119800012345" }, accepted);

        var problems = inputs.Select(LibyaAlRaqmAlWatani.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<LibyaAlRaqmAlWataniException>(() => LibyaAlRaqmAlWatani.Parse("\u00a719800012345"));
        Assert.Equal(LibyaAlRaqmAlWataniError.Characters, thrown.Error);
        Assert.False(LibyaAlRaqmAlWatani.TryParse("\u00a719800012345", out _));
    }
}
