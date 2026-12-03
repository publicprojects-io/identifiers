// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class EnglandNationalHealthServiceNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "943 476 5919";
        if (EnglandNationalHealthServiceNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(EnglandNationalHealthServiceNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(EnglandNationalHealthServiceNumberError error) => error switch
        {
                EnglandNationalHealthServiceNumberError.Characters => "This number contains characters that are not allowed.",
                EnglandNationalHealthServiceNumberError.Length => "This number has the wrong number of characters.",
                EnglandNationalHealthServiceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                EnglandNationalHealthServiceNumberError.Date => "The date of birth in this number is not a real date.",
                EnglandNationalHealthServiceNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = EnglandNationalHealthServiceNumber.Validate("\u00a743 476 5919");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(EnglandNationalHealthServiceNumber id) => $"stored {id.Value.Length} characters";

        var id = EnglandNationalHealthServiceNumber.Parse("943 476 5919");
        Assert.Equal("9434765919", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("9434765919", EnglandNationalHealthServiceNumber.Compact("943 476 5919"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["943 476 5919", "\u00a743 476 5919", ""];
        var accepted = inputs.Where(EnglandNationalHealthServiceNumber.IsValid).ToArray();
        Assert.Equal(new[] { "943 476 5919" }, accepted);

        var problems = inputs.Select(EnglandNationalHealthServiceNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<EnglandNationalHealthServiceNumberException>(() => EnglandNationalHealthServiceNumber.Parse("\u00a743 476 5919"));
        Assert.Equal(EnglandNationalHealthServiceNumberError.Characters, thrown.Error);
        Assert.False(EnglandNationalHealthServiceNumber.TryParse("\u00a743 476 5919", out _));
    }
}
