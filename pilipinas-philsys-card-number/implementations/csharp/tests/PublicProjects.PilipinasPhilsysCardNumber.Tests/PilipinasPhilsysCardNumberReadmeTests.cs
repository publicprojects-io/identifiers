// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PilipinasPhilsysCardNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1234-5678-9012-3456";
        if (PilipinasPhilsysCardNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PilipinasPhilsysCardNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PilipinasPhilsysCardNumberError error) => error switch
        {
                PilipinasPhilsysCardNumberError.Characters => "This number contains characters that are not allowed.",
                PilipinasPhilsysCardNumberError.Length => "This number has the wrong number of characters.",
                PilipinasPhilsysCardNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                PilipinasPhilsysCardNumberError.Date => "The date of birth in this number is not a real date.",
                PilipinasPhilsysCardNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PilipinasPhilsysCardNumber.Validate("\u00a7234-5678-9012-3456");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PilipinasPhilsysCardNumber id) => $"stored {id.Value.Length} characters";

        var id = PilipinasPhilsysCardNumber.Parse("1234-5678-9012-3456");
        Assert.Equal("1234567890123456", id.Value);
        Assert.Equal("stored 16 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1234567890123456", PilipinasPhilsysCardNumber.Compact("1234-5678-9012-3456"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1234-5678-9012-3456", "\u00a7234-5678-9012-3456", ""];
        var accepted = inputs.Where(PilipinasPhilsysCardNumber.IsValid).ToArray();
        Assert.Equal(new[] { "1234-5678-9012-3456" }, accepted);

        var problems = inputs.Select(PilipinasPhilsysCardNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PilipinasPhilsysCardNumberException>(() => PilipinasPhilsysCardNumber.Parse("\u00a7234-5678-9012-3456"));
        Assert.Equal(PilipinasPhilsysCardNumberError.Characters, thrown.Error);
        Assert.False(PilipinasPhilsysCardNumber.TryParse("\u00a7234-5678-9012-3456", out _));
    }
}
