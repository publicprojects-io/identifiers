// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PeruDocumentoNacionalDeIdentidadReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "10117410-2";
        if (PeruDocumentoNacionalDeIdentidad.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PeruDocumentoNacionalDeIdentidad.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PeruDocumentoNacionalDeIdentidadError error) => error switch
        {
                PeruDocumentoNacionalDeIdentidadError.Characters => "This number contains characters that are not allowed.",
                PeruDocumentoNacionalDeIdentidadError.Length => "This number has the wrong number of characters.",
                PeruDocumentoNacionalDeIdentidadError.Checksum => "This number looks mistyped: its check digit does not match.",
                PeruDocumentoNacionalDeIdentidadError.Date => "The date of birth in this number is not a real date.",
                PeruDocumentoNacionalDeIdentidadError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PeruDocumentoNacionalDeIdentidad.Validate("\u00a70117410-2");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PeruDocumentoNacionalDeIdentidad id) => $"stored {id.Value.Length} characters";

        var id = PeruDocumentoNacionalDeIdentidad.Parse("10117410-2");
        Assert.Equal("101174102", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("101174102", PeruDocumentoNacionalDeIdentidad.Compact("10117410-2"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["10117410-2", "\u00a70117410-2", ""];
        var accepted = inputs.Where(PeruDocumentoNacionalDeIdentidad.IsValid).ToArray();
        Assert.Equal(new[] { "10117410-2" }, accepted);

        var problems = inputs.Select(PeruDocumentoNacionalDeIdentidad.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PeruDocumentoNacionalDeIdentidadException>(() => PeruDocumentoNacionalDeIdentidad.Parse("\u00a70117410-2"));
        Assert.Equal(PeruDocumentoNacionalDeIdentidadError.Characters, thrown.Error);
        Assert.False(PeruDocumentoNacionalDeIdentidad.TryParse("\u00a70117410-2", out _));
    }
}
