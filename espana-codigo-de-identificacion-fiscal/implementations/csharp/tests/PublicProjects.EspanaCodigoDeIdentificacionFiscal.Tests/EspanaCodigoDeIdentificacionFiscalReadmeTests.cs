// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class EspanaCodigoDeIdentificacionFiscalReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "12345678Z";
        if (EspanaCodigoDeIdentificacionFiscal.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(EspanaCodigoDeIdentificacionFiscal.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(EspanaCodigoDeIdentificacionFiscalError error) => error switch
        {
                EspanaCodigoDeIdentificacionFiscalError.Characters => "This number contains characters that are not allowed.",
                EspanaCodigoDeIdentificacionFiscalError.Length => "This number has the wrong number of characters.",
                EspanaCodigoDeIdentificacionFiscalError.Checksum => "This number looks mistyped: its check digit does not match.",
                EspanaCodigoDeIdentificacionFiscalError.Date => "The date of birth in this number is not a real date.",
                EspanaCodigoDeIdentificacionFiscalError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = EspanaCodigoDeIdentificacionFiscal.Validate("\u00a72345678Z");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(EspanaCodigoDeIdentificacionFiscal id) => $"stored {id.Value.Length} characters";

        var id = EspanaCodigoDeIdentificacionFiscal.Parse("12345678Z");
        Assert.Equal("12345678Z", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("12345678Z", EspanaCodigoDeIdentificacionFiscal.Compact("12345678Z"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["12345678Z", "\u00a72345678Z", ""];
        var accepted = inputs.Where(EspanaCodigoDeIdentificacionFiscal.IsValid).ToArray();
        Assert.Equal(new[] { "12345678Z" }, accepted);

        var problems = inputs.Select(EspanaCodigoDeIdentificacionFiscal.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<EspanaCodigoDeIdentificacionFiscalException>(() => EspanaCodigoDeIdentificacionFiscal.Parse("\u00a72345678Z"));
        Assert.Equal(EspanaCodigoDeIdentificacionFiscalError.Characters, thrown.Error);
        Assert.False(EspanaCodigoDeIdentificacionFiscal.TryParse("\u00a72345678Z", out _));
    }
}
