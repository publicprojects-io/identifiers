// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class ArgentinaCodigoUnicoDeIdentificacionLaboralReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "20-12345678-6";
        if (ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(ArgentinaCodigoUnicoDeIdentificacionLaboralError error) => error switch
        {
                ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters => "This number contains characters that are not allowed.",
                ArgentinaCodigoUnicoDeIdentificacionLaboralError.Length => "This number has the wrong number of characters.",
                ArgentinaCodigoUnicoDeIdentificacionLaboralError.Checksum => "This number looks mistyped: its check digit does not match.",
                ArgentinaCodigoUnicoDeIdentificacionLaboralError.Date => "The date of birth in this number is not a real date.",
                ArgentinaCodigoUnicoDeIdentificacionLaboralError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate("\u00a70-12345678-6");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(ArgentinaCodigoUnicoDeIdentificacionLaboral id) => $"stored {id.Value.Length} characters";

        var id = ArgentinaCodigoUnicoDeIdentificacionLaboral.Parse("20-12345678-6");
        Assert.Equal("20123456786", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("20123456786", ArgentinaCodigoUnicoDeIdentificacionLaboral.Compact("20-12345678-6"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["20-12345678-6", "\u00a70-12345678-6", ""];
        var accepted = inputs.Where(ArgentinaCodigoUnicoDeIdentificacionLaboral.IsValid).ToArray();
        Assert.Equal(new[] { "20-12345678-6" }, accepted);

        var problems = inputs.Select(ArgentinaCodigoUnicoDeIdentificacionLaboral.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<ArgentinaCodigoUnicoDeIdentificacionLaboralException>(() => ArgentinaCodigoUnicoDeIdentificacionLaboral.Parse("\u00a70-12345678-6"));
        Assert.Equal(ArgentinaCodigoUnicoDeIdentificacionLaboralError.Characters, thrown.Error);
        Assert.False(ArgentinaCodigoUnicoDeIdentificacionLaboral.TryParse("\u00a70-12345678-6", out _));
    }
}
