// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class TurkiyeTcKimlikNumarasiReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "10000000146";
        if (TurkiyeTcKimlikNumarasi.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(TurkiyeTcKimlikNumarasi.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(TurkiyeTcKimlikNumarasiError error) => error switch
        {
                TurkiyeTcKimlikNumarasiError.Characters => "This number contains characters that are not allowed.",
                TurkiyeTcKimlikNumarasiError.Length => "This number has the wrong number of characters.",
                TurkiyeTcKimlikNumarasiError.Checksum => "This number looks mistyped: its check digit does not match.",
                TurkiyeTcKimlikNumarasiError.Date => "The date of birth in this number is not a real date.",
                TurkiyeTcKimlikNumarasiError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = TurkiyeTcKimlikNumarasi.Validate("\u00a70000000146");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(TurkiyeTcKimlikNumarasi id) => $"stored {id.Value.Length} characters";

        var id = TurkiyeTcKimlikNumarasi.Parse("10000000146");
        Assert.Equal("10000000146", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("10000000146", TurkiyeTcKimlikNumarasi.Compact("10000000146"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["10000000146", "\u00a70000000146", ""];
        var accepted = inputs.Where(TurkiyeTcKimlikNumarasi.IsValid).ToArray();
        Assert.Equal(new[] { "10000000146" }, accepted);

        var problems = inputs.Select(TurkiyeTcKimlikNumarasi.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<TurkiyeTcKimlikNumarasiException>(() => TurkiyeTcKimlikNumarasi.Parse("\u00a70000000146"));
        Assert.Equal(TurkiyeTcKimlikNumarasiError.Characters, thrown.Error);
        Assert.False(TurkiyeTcKimlikNumarasi.TryParse("\u00a70000000146", out _));
    }
}
