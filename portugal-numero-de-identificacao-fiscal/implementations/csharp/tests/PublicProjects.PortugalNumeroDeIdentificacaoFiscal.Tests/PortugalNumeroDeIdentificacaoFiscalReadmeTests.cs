// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PortugalNumeroDeIdentificacaoFiscalReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "123456789";
        if (PortugalNumeroDeIdentificacaoFiscal.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PortugalNumeroDeIdentificacaoFiscal.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PortugalNumeroDeIdentificacaoFiscalError error) => error switch
        {
                PortugalNumeroDeIdentificacaoFiscalError.Characters => "This number contains characters that are not allowed.",
                PortugalNumeroDeIdentificacaoFiscalError.Length => "This number has the wrong number of characters.",
                PortugalNumeroDeIdentificacaoFiscalError.Checksum => "This number looks mistyped: its check digit does not match.",
                PortugalNumeroDeIdentificacaoFiscalError.Date => "The date of birth in this number is not a real date.",
                PortugalNumeroDeIdentificacaoFiscalError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PortugalNumeroDeIdentificacaoFiscal.Validate("\u00a723456789");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PortugalNumeroDeIdentificacaoFiscal id) => $"stored {id.Value.Length} characters";

        var id = PortugalNumeroDeIdentificacaoFiscal.Parse("123456789");
        Assert.Equal("123456789", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("123456789", PortugalNumeroDeIdentificacaoFiscal.Compact("123456789"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["123456789", "\u00a723456789", ""];
        var accepted = inputs.Where(PortugalNumeroDeIdentificacaoFiscal.IsValid).ToArray();
        Assert.Equal(new[] { "123456789" }, accepted);

        var problems = inputs.Select(PortugalNumeroDeIdentificacaoFiscal.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PortugalNumeroDeIdentificacaoFiscalException>(() => PortugalNumeroDeIdentificacaoFiscal.Parse("\u00a723456789"));
        Assert.Equal(PortugalNumeroDeIdentificacaoFiscalError.Characters, thrown.Error);
        Assert.False(PortugalNumeroDeIdentificacaoFiscal.TryParse("\u00a723456789", out _));
    }
}
