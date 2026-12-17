// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class UnitedKingdomNationalHealthServiceNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "943 476 5919";
        if (UnitedKingdomNationalHealthServiceNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(UnitedKingdomNationalHealthServiceNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(UnitedKingdomNationalHealthServiceNumberError error) => error switch
        {
                UnitedKingdomNationalHealthServiceNumberError.Characters => "This number contains characters that are not allowed.",
                UnitedKingdomNationalHealthServiceNumberError.Length => "This number has the wrong number of characters.",
                UnitedKingdomNationalHealthServiceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                UnitedKingdomNationalHealthServiceNumberError.Date => "The date of birth in this number is not a real date.",
                UnitedKingdomNationalHealthServiceNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = UnitedKingdomNationalHealthServiceNumber.Validate("\u00a743 476 5919");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(UnitedKingdomNationalHealthServiceNumber id) => $"stored {id.Value.Length} characters";

        var id = UnitedKingdomNationalHealthServiceNumber.Parse("943 476 5919");
        Assert.Equal("9434765919", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("9434765919", UnitedKingdomNationalHealthServiceNumber.Compact("943 476 5919"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["943 476 5919", "\u00a743 476 5919", ""];
        var accepted = inputs.Where(UnitedKingdomNationalHealthServiceNumber.IsValid).ToArray();
        Assert.Equal(new[] { "943 476 5919" }, accepted);

        var problems = inputs.Select(UnitedKingdomNationalHealthServiceNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<UnitedKingdomNationalHealthServiceNumberException>(() => UnitedKingdomNationalHealthServiceNumber.Parse("\u00a743 476 5919"));
        Assert.Equal(UnitedKingdomNationalHealthServiceNumberError.Characters, thrown.Error);
        Assert.False(UnitedKingdomNationalHealthServiceNumber.TryParse("\u00a743 476 5919", out _));
    }
}
