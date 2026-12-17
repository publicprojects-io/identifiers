// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class CostaRicaCedulaDeIdentidadReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1-0613-0584";
        if (CostaRicaCedulaDeIdentidad.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(CostaRicaCedulaDeIdentidad.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(CostaRicaCedulaDeIdentidadError error) => error switch
        {
                CostaRicaCedulaDeIdentidadError.Characters => "This number contains characters that are not allowed.",
                CostaRicaCedulaDeIdentidadError.Length => "This number has the wrong number of characters.",
                CostaRicaCedulaDeIdentidadError.Checksum => "This number looks mistyped: its check digit does not match.",
                CostaRicaCedulaDeIdentidadError.Date => "The date of birth in this number is not a real date.",
                CostaRicaCedulaDeIdentidadError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = CostaRicaCedulaDeIdentidad.Validate("\u00a7-0613-0584");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(CostaRicaCedulaDeIdentidad id) => $"stored {id.Value.Length} characters";

        var id = CostaRicaCedulaDeIdentidad.Parse("1-0613-0584");
        Assert.Equal("106130584", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("106130584", CostaRicaCedulaDeIdentidad.Compact("1-0613-0584"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1-0613-0584", "\u00a7-0613-0584", ""];
        var accepted = inputs.Where(CostaRicaCedulaDeIdentidad.IsValid).ToArray();
        Assert.Equal(new[] { "1-0613-0584" }, accepted);

        var problems = inputs.Select(CostaRicaCedulaDeIdentidad.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<CostaRicaCedulaDeIdentidadException>(() => CostaRicaCedulaDeIdentidad.Parse("\u00a7-0613-0584"));
        Assert.Equal(CostaRicaCedulaDeIdentidadError.Characters, thrown.Error);
        Assert.False(CostaRicaCedulaDeIdentidad.TryParse("\u00a7-0613-0584", out _));
    }
}
