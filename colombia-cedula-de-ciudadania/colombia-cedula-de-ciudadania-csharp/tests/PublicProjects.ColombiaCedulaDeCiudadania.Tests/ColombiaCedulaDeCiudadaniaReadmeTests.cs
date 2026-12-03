// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class ColombiaCedulaDeCiudadaniaReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1.020.304.050";
        if (ColombiaCedulaDeCiudadania.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(ColombiaCedulaDeCiudadania.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(ColombiaCedulaDeCiudadaniaError error) => error switch
        {
                ColombiaCedulaDeCiudadaniaError.Characters => "This number contains characters that are not allowed.",
                ColombiaCedulaDeCiudadaniaError.Length => "This number has the wrong number of characters.",
                ColombiaCedulaDeCiudadaniaError.Checksum => "This number looks mistyped: its check digit does not match.",
                ColombiaCedulaDeCiudadaniaError.Date => "The date of birth in this number is not a real date.",
                ColombiaCedulaDeCiudadaniaError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = ColombiaCedulaDeCiudadania.Validate("\u00a7.020.304.050");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(ColombiaCedulaDeCiudadania id) => $"stored {id.Value.Length} characters";

        var id = ColombiaCedulaDeCiudadania.Parse("1.020.304.050");
        Assert.Equal("1020304050", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1020304050", ColombiaCedulaDeCiudadania.Compact("1.020.304.050"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1.020.304.050", "\u00a7.020.304.050", ""];
        var accepted = inputs.Where(ColombiaCedulaDeCiudadania.IsValid).ToArray();
        Assert.Equal(new[] { "1.020.304.050" }, accepted);

        var problems = inputs.Select(ColombiaCedulaDeCiudadania.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<ColombiaCedulaDeCiudadaniaException>(() => ColombiaCedulaDeCiudadania.Parse("\u00a7.020.304.050"));
        Assert.Equal(ColombiaCedulaDeCiudadaniaError.Characters, thrown.Error);
        Assert.False(ColombiaCedulaDeCiudadania.TryParse("\u00a7.020.304.050", out _));
    }
}
