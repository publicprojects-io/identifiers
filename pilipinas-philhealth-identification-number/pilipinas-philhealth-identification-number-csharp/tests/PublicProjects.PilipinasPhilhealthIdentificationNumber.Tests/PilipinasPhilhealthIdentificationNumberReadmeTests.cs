// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PilipinasPhilhealthIdentificationNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "12-345678901-2";
        if (PilipinasPhilhealthIdentificationNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PilipinasPhilhealthIdentificationNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PilipinasPhilhealthIdentificationNumberError error) => error switch
        {
                PilipinasPhilhealthIdentificationNumberError.Characters => "This number contains characters that are not allowed.",
                PilipinasPhilhealthIdentificationNumberError.Length => "This number has the wrong number of characters.",
                PilipinasPhilhealthIdentificationNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                PilipinasPhilhealthIdentificationNumberError.Date => "The date of birth in this number is not a real date.",
                PilipinasPhilhealthIdentificationNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PilipinasPhilhealthIdentificationNumber.Validate("\u00a72-345678901-2");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PilipinasPhilhealthIdentificationNumber id) => $"stored {id.Value.Length} characters";

        var id = PilipinasPhilhealthIdentificationNumber.Parse("12-345678901-2");
        Assert.Equal("123456789012", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("123456789012", PilipinasPhilhealthIdentificationNumber.Compact("12-345678901-2"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["12-345678901-2", "\u00a72-345678901-2", ""];
        var accepted = inputs.Where(PilipinasPhilhealthIdentificationNumber.IsValid).ToArray();
        Assert.Equal(new[] { "12-345678901-2" }, accepted);

        var problems = inputs.Select(PilipinasPhilhealthIdentificationNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PilipinasPhilhealthIdentificationNumberException>(() => PilipinasPhilhealthIdentificationNumber.Parse("\u00a72-345678901-2"));
        Assert.Equal(PilipinasPhilhealthIdentificationNumberError.Characters, thrown.Error);
        Assert.False(PilipinasPhilhealthIdentificationNumber.TryParse("\u00a72-345678901-2", out _));
    }
}
