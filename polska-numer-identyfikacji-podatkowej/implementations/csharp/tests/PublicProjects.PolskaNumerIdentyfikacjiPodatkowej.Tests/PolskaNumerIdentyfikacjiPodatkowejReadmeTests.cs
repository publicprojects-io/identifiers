// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PolskaNumerIdentyfikacjiPodatkowejReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "123-456-32-18";
        if (PolskaNumerIdentyfikacjiPodatkowej.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PolskaNumerIdentyfikacjiPodatkowej.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PolskaNumerIdentyfikacjiPodatkowejError error) => error switch
        {
                PolskaNumerIdentyfikacjiPodatkowejError.Characters => "This number contains characters that are not allowed.",
                PolskaNumerIdentyfikacjiPodatkowejError.Length => "This number has the wrong number of characters.",
                PolskaNumerIdentyfikacjiPodatkowejError.Checksum => "This number looks mistyped: its check digit does not match.",
                PolskaNumerIdentyfikacjiPodatkowejError.Date => "The date of birth in this number is not a real date.",
                PolskaNumerIdentyfikacjiPodatkowejError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PolskaNumerIdentyfikacjiPodatkowej.Validate("\u00a723-456-32-18");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PolskaNumerIdentyfikacjiPodatkowej id) => $"stored {id.Value.Length} characters";

        var id = PolskaNumerIdentyfikacjiPodatkowej.Parse("123-456-32-18");
        Assert.Equal("1234563218", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1234563218", PolskaNumerIdentyfikacjiPodatkowej.Compact("123-456-32-18"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["123-456-32-18", "\u00a723-456-32-18", ""];
        var accepted = inputs.Where(PolskaNumerIdentyfikacjiPodatkowej.IsValid).ToArray();
        Assert.Equal(new[] { "123-456-32-18" }, accepted);

        var problems = inputs.Select(PolskaNumerIdentyfikacjiPodatkowej.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PolskaNumerIdentyfikacjiPodatkowejException>(() => PolskaNumerIdentyfikacjiPodatkowej.Parse("\u00a723-456-32-18"));
        Assert.Equal(PolskaNumerIdentyfikacjiPodatkowejError.Characters, thrown.Error);
        Assert.False(PolskaNumerIdentyfikacjiPodatkowej.TryParse("\u00a723-456-32-18", out _));
    }
}
