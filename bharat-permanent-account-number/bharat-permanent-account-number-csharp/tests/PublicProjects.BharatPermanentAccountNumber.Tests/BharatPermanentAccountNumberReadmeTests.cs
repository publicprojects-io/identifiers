// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class BharatPermanentAccountNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "ABCPE1234F";
        if (BharatPermanentAccountNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(BharatPermanentAccountNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(BharatPermanentAccountNumberError error) => error switch
        {
                BharatPermanentAccountNumberError.Characters => "This number contains characters that are not allowed.",
                BharatPermanentAccountNumberError.Length => "This number has the wrong number of characters.",
                BharatPermanentAccountNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                BharatPermanentAccountNumberError.Date => "The date of birth in this number is not a real date.",
                BharatPermanentAccountNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = BharatPermanentAccountNumber.Validate("\u00a7BCPE1234F");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(BharatPermanentAccountNumber id) => $"stored {id.Value.Length} characters";

        var id = BharatPermanentAccountNumber.Parse("ABCPE1234F");
        Assert.Equal("ABCPE1234F", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("ABCPE1234F", BharatPermanentAccountNumber.Compact("ABCPE1234F"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["ABCPE1234F", "\u00a7BCPE1234F", ""];
        var accepted = inputs.Where(BharatPermanentAccountNumber.IsValid).ToArray();
        Assert.Equal(new[] { "ABCPE1234F" }, accepted);

        var problems = inputs.Select(BharatPermanentAccountNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<BharatPermanentAccountNumberException>(() => BharatPermanentAccountNumber.Parse("\u00a7BCPE1234F"));
        Assert.Equal(BharatPermanentAccountNumberError.Characters, thrown.Error);
        Assert.False(BharatPermanentAccountNumber.TryParse("\u00a7BCPE1234F", out _));
    }
}
