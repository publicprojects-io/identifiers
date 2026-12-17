// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class ItaliaCodiceFiscaleReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "RSSMRA85T10A562S";
        if (ItaliaCodiceFiscale.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(ItaliaCodiceFiscale.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(ItaliaCodiceFiscaleError error) => error switch
        {
                ItaliaCodiceFiscaleError.Characters => "This number contains characters that are not allowed.",
                ItaliaCodiceFiscaleError.Length => "This number has the wrong number of characters.",
                ItaliaCodiceFiscaleError.Checksum => "This number looks mistyped: its check digit does not match.",
                ItaliaCodiceFiscaleError.Date => "The date of birth in this number is not a real date.",
                ItaliaCodiceFiscaleError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = ItaliaCodiceFiscale.Validate("\u00a7SSMRA85T10A562S");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(ItaliaCodiceFiscale id) => $"stored {id.Value.Length} characters";

        var id = ItaliaCodiceFiscale.Parse("RSSMRA85T10A562S");
        Assert.Equal("RSSMRA85T10A562S", id.Value);
        Assert.Equal("stored 16 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("RSSMRA85T10A562S", ItaliaCodiceFiscale.Compact("RSSMRA85T10A562S"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["RSSMRA85T10A562S", "\u00a7SSMRA85T10A562S", ""];
        var accepted = inputs.Where(ItaliaCodiceFiscale.IsValid).ToArray();
        Assert.Equal(new[] { "RSSMRA85T10A562S" }, accepted);

        var problems = inputs.Select(ItaliaCodiceFiscale.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<ItaliaCodiceFiscaleException>(() => ItaliaCodiceFiscale.Parse("\u00a7SSMRA85T10A562S"));
        Assert.Equal(ItaliaCodiceFiscaleError.Characters, thrown.Error);
        Assert.False(ItaliaCodiceFiscale.TryParse("\u00a7SSMRA85T10A562S", out _));
    }
}
