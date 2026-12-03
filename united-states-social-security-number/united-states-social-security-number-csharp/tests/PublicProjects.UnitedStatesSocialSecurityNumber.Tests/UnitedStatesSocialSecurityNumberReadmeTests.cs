// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class UnitedStatesSocialSecurityNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "123-45-6789";
        if (UnitedStatesSocialSecurityNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(UnitedStatesSocialSecurityNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(UnitedStatesSocialSecurityNumberError error) => error switch
        {
                UnitedStatesSocialSecurityNumberError.Characters => "This number contains characters that are not allowed.",
                UnitedStatesSocialSecurityNumberError.Length => "This number has the wrong number of characters.",
                UnitedStatesSocialSecurityNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                UnitedStatesSocialSecurityNumberError.Date => "The date of birth in this number is not a real date.",
                UnitedStatesSocialSecurityNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = UnitedStatesSocialSecurityNumber.Validate("\u00a723-45-6789");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(UnitedStatesSocialSecurityNumber id) => $"stored {id.Value.Length} characters";

        var id = UnitedStatesSocialSecurityNumber.Parse("123-45-6789");
        Assert.Equal("123456789", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("123456789", UnitedStatesSocialSecurityNumber.Compact("123-45-6789"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["123-45-6789", "\u00a723-45-6789", ""];
        var accepted = inputs.Where(UnitedStatesSocialSecurityNumber.IsValid).ToArray();
        Assert.Equal(new[] { "123-45-6789" }, accepted);

        var problems = inputs.Select(UnitedStatesSocialSecurityNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<UnitedStatesSocialSecurityNumberException>(() => UnitedStatesSocialSecurityNumber.Parse("\u00a723-45-6789"));
        Assert.Equal(UnitedStatesSocialSecurityNumberError.Characters, thrown.Error);
        Assert.False(UnitedStatesSocialSecurityNumber.TryParse("\u00a723-45-6789", out _));
    }
}
