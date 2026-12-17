// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class UgandaNationalIdentificationNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "CM90123456ABCD";
        if (UgandaNationalIdentificationNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(UgandaNationalIdentificationNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(UgandaNationalIdentificationNumberError error) => error switch
        {
                UgandaNationalIdentificationNumberError.Characters => "This number contains characters that are not allowed.",
                UgandaNationalIdentificationNumberError.Length => "This number has the wrong number of characters.",
                UgandaNationalIdentificationNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                UgandaNationalIdentificationNumberError.Date => "The date of birth in this number is not a real date.",
                UgandaNationalIdentificationNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = UgandaNationalIdentificationNumber.Validate("\u00a7M90123456ABCD");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(UgandaNationalIdentificationNumber id) => $"stored {id.Value.Length} characters";

        var id = UgandaNationalIdentificationNumber.Parse("CM90123456ABCD");
        Assert.Equal("CM90123456ABCD", id.Value);
        Assert.Equal("stored 14 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("CM90123456ABCD", UgandaNationalIdentificationNumber.Compact("CM90123456ABCD"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["CM90123456ABCD", "\u00a7M90123456ABCD", ""];
        var accepted = inputs.Where(UgandaNationalIdentificationNumber.IsValid).ToArray();
        Assert.Equal(new[] { "CM90123456ABCD" }, accepted);

        var problems = inputs.Select(UgandaNationalIdentificationNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<UgandaNationalIdentificationNumberException>(() => UgandaNationalIdentificationNumber.Parse("\u00a7M90123456ABCD"));
        Assert.Equal(UgandaNationalIdentificationNumberError.Characters, thrown.Error);
        Assert.False(UgandaNationalIdentificationNumber.TryParse("\u00a7M90123456ABCD", out _));
    }
}
