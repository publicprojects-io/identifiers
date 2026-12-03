// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class MagyarorszagTajSzamReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "111 111 110";
        if (MagyarorszagTajSzam.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(MagyarorszagTajSzam.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(MagyarorszagTajSzamError error) => error switch
        {
                MagyarorszagTajSzamError.Characters => "This number contains characters that are not allowed.",
                MagyarorszagTajSzamError.Length => "This number has the wrong number of characters.",
                MagyarorszagTajSzamError.Checksum => "This number looks mistyped: its check digit does not match.",
                MagyarorszagTajSzamError.Date => "The date of birth in this number is not a real date.",
                MagyarorszagTajSzamError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = MagyarorszagTajSzam.Validate("\u00a711 111 110");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(MagyarorszagTajSzam id) => $"stored {id.Value.Length} characters";

        var id = MagyarorszagTajSzam.Parse("111 111 110");
        Assert.Equal("111111110", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("111111110", MagyarorszagTajSzam.Compact("111 111 110"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["111 111 110", "\u00a711 111 110", ""];
        var accepted = inputs.Where(MagyarorszagTajSzam.IsValid).ToArray();
        Assert.Equal(new[] { "111 111 110" }, accepted);

        var problems = inputs.Select(MagyarorszagTajSzam.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<MagyarorszagTajSzamException>(() => MagyarorszagTajSzam.Parse("\u00a711 111 110"));
        Assert.Equal(MagyarorszagTajSzamError.Characters, thrown.Error);
        Assert.False(MagyarorszagTajSzam.TryParse("\u00a711 111 110", out _));
    }
}
