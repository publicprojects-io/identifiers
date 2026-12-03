// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class EcuadorCedulaDeIdentidadReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1710034065";
        if (EcuadorCedulaDeIdentidad.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(EcuadorCedulaDeIdentidad.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(EcuadorCedulaDeIdentidadError error) => error switch
        {
                EcuadorCedulaDeIdentidadError.Characters => "This number contains characters that are not allowed.",
                EcuadorCedulaDeIdentidadError.Length => "This number has the wrong number of characters.",
                EcuadorCedulaDeIdentidadError.Checksum => "This number looks mistyped: its check digit does not match.",
                EcuadorCedulaDeIdentidadError.Date => "The date of birth in this number is not a real date.",
                EcuadorCedulaDeIdentidadError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = EcuadorCedulaDeIdentidad.Validate("\u00a7710034065");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(EcuadorCedulaDeIdentidad id) => $"stored {id.Value.Length} characters";

        var id = EcuadorCedulaDeIdentidad.Parse("1710034065");
        Assert.Equal("1710034065", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1710034065", EcuadorCedulaDeIdentidad.Compact("1710034065"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1710034065", "\u00a7710034065", ""];
        var accepted = inputs.Where(EcuadorCedulaDeIdentidad.IsValid).ToArray();
        Assert.Equal(new[] { "1710034065" }, accepted);

        var problems = inputs.Select(EcuadorCedulaDeIdentidad.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<EcuadorCedulaDeIdentidadException>(() => EcuadorCedulaDeIdentidad.Parse("\u00a7710034065"));
        Assert.Equal(EcuadorCedulaDeIdentidadError.Characters, thrown.Error);
        Assert.False(EcuadorCedulaDeIdentidad.TryParse("\u00a7710034065", out _));
    }
}
