// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class UnitedKingdomNationalInsuranceNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "AB 12 34 56 C";
        if (UnitedKingdomNationalInsuranceNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(UnitedKingdomNationalInsuranceNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(UnitedKingdomNationalInsuranceNumberError error) => error switch
        {
                UnitedKingdomNationalInsuranceNumberError.Characters => "This number contains characters that are not allowed.",
                UnitedKingdomNationalInsuranceNumberError.Length => "This number has the wrong number of characters.",
                UnitedKingdomNationalInsuranceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                UnitedKingdomNationalInsuranceNumberError.Date => "The date of birth in this number is not a real date.",
                UnitedKingdomNationalInsuranceNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = UnitedKingdomNationalInsuranceNumber.Validate("\u00a7B 12 34 56 C");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(UnitedKingdomNationalInsuranceNumber id) => $"stored {id.Value.Length} characters";

        var id = UnitedKingdomNationalInsuranceNumber.Parse("AB 12 34 56 C");
        Assert.Equal("AB123456C", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("AB123456C", UnitedKingdomNationalInsuranceNumber.Compact("AB 12 34 56 C"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["AB 12 34 56 C", "\u00a7B 12 34 56 C", ""];
        var accepted = inputs.Where(UnitedKingdomNationalInsuranceNumber.IsValid).ToArray();
        Assert.Equal(new[] { "AB 12 34 56 C" }, accepted);

        var problems = inputs.Select(UnitedKingdomNationalInsuranceNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<UnitedKingdomNationalInsuranceNumberException>(() => UnitedKingdomNationalInsuranceNumber.Parse("\u00a7B 12 34 56 C"));
        Assert.Equal(UnitedKingdomNationalInsuranceNumberError.Characters, thrown.Error);
        Assert.False(UnitedKingdomNationalInsuranceNumber.TryParse("\u00a7B 12 34 56 C", out _));
    }
}
