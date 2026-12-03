// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class GuatemalaCodigoUnicoDeIdentificacionReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "2643 13860 0101";
        if (GuatemalaCodigoUnicoDeIdentificacion.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(GuatemalaCodigoUnicoDeIdentificacion.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(GuatemalaCodigoUnicoDeIdentificacionError error) => error switch
        {
                GuatemalaCodigoUnicoDeIdentificacionError.Characters => "This number contains characters that are not allowed.",
                GuatemalaCodigoUnicoDeIdentificacionError.Length => "This number has the wrong number of characters.",
                GuatemalaCodigoUnicoDeIdentificacionError.Checksum => "This number looks mistyped: its check digit does not match.",
                GuatemalaCodigoUnicoDeIdentificacionError.Date => "The date of birth in this number is not a real date.",
                GuatemalaCodigoUnicoDeIdentificacionError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = GuatemalaCodigoUnicoDeIdentificacion.Validate("\u00a7643 13860 0101");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(GuatemalaCodigoUnicoDeIdentificacion id) => $"stored {id.Value.Length} characters";

        var id = GuatemalaCodigoUnicoDeIdentificacion.Parse("2643 13860 0101");
        Assert.Equal("2643138600101", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("2643138600101", GuatemalaCodigoUnicoDeIdentificacion.Compact("2643 13860 0101"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["2643 13860 0101", "\u00a7643 13860 0101", ""];
        var accepted = inputs.Where(GuatemalaCodigoUnicoDeIdentificacion.IsValid).ToArray();
        Assert.Equal(new[] { "2643 13860 0101" }, accepted);

        var problems = inputs.Select(GuatemalaCodigoUnicoDeIdentificacion.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<GuatemalaCodigoUnicoDeIdentificacionException>(() => GuatemalaCodigoUnicoDeIdentificacion.Parse("\u00a7643 13860 0101"));
        Assert.Equal(GuatemalaCodigoUnicoDeIdentificacionError.Characters, thrown.Error);
        Assert.False(GuatemalaCodigoUnicoDeIdentificacion.TryParse("\u00a7643 13860 0101", out _));
    }
}
