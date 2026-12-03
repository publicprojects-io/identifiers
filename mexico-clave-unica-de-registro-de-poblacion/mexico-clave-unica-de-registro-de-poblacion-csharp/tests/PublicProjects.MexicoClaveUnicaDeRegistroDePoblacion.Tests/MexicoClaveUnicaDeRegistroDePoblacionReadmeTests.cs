// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class MexicoClaveUnicaDeRegistroDePoblacionReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "GODE561231HDFRRN00";
        if (MexicoClaveUnicaDeRegistroDePoblacion.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(MexicoClaveUnicaDeRegistroDePoblacion.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(MexicoClaveUnicaDeRegistroDePoblacionError error) => error switch
        {
                MexicoClaveUnicaDeRegistroDePoblacionError.Characters => "This number contains characters that are not allowed.",
                MexicoClaveUnicaDeRegistroDePoblacionError.Length => "This number has the wrong number of characters.",
                MexicoClaveUnicaDeRegistroDePoblacionError.Checksum => "This number looks mistyped: its check digit does not match.",
                MexicoClaveUnicaDeRegistroDePoblacionError.Date => "The date of birth in this number is not a real date.",
                MexicoClaveUnicaDeRegistroDePoblacionError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = MexicoClaveUnicaDeRegistroDePoblacion.Validate("\u00a7ODE561231HDFRRN00");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(MexicoClaveUnicaDeRegistroDePoblacion id) => $"stored {id.Value.Length} characters";

        var id = MexicoClaveUnicaDeRegistroDePoblacion.Parse("GODE561231HDFRRN00");
        Assert.Equal("GODE561231HDFRRN00", id.Value);
        Assert.Equal("stored 18 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("GODE561231HDFRRN00", MexicoClaveUnicaDeRegistroDePoblacion.Compact("GODE561231HDFRRN00"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["GODE561231HDFRRN00", "\u00a7ODE561231HDFRRN00", ""];
        var accepted = inputs.Where(MexicoClaveUnicaDeRegistroDePoblacion.IsValid).ToArray();
        Assert.Equal(new[] { "GODE561231HDFRRN00" }, accepted);

        var problems = inputs.Select(MexicoClaveUnicaDeRegistroDePoblacion.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<MexicoClaveUnicaDeRegistroDePoblacionException>(() => MexicoClaveUnicaDeRegistroDePoblacion.Parse("\u00a7ODE561231HDFRRN00"));
        Assert.Equal(MexicoClaveUnicaDeRegistroDePoblacionError.Characters, thrown.Error);
        Assert.False(MexicoClaveUnicaDeRegistroDePoblacion.TryParse("\u00a7ODE561231HDFRRN00", out _));
    }
}
