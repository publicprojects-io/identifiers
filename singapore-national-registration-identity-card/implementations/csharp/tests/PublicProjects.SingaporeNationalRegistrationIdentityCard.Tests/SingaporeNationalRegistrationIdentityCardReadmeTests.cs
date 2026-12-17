// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SingaporeNationalRegistrationIdentityCardReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "S1234567D";
        if (SingaporeNationalRegistrationIdentityCard.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SingaporeNationalRegistrationIdentityCard.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SingaporeNationalRegistrationIdentityCardError error) => error switch
        {
                SingaporeNationalRegistrationIdentityCardError.Characters => "This number contains characters that are not allowed.",
                SingaporeNationalRegistrationIdentityCardError.Length => "This number has the wrong number of characters.",
                SingaporeNationalRegistrationIdentityCardError.Checksum => "This number looks mistyped: its check digit does not match.",
                SingaporeNationalRegistrationIdentityCardError.Date => "The date of birth in this number is not a real date.",
                SingaporeNationalRegistrationIdentityCardError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SingaporeNationalRegistrationIdentityCard.Validate("\u00a71234567D");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SingaporeNationalRegistrationIdentityCard id) => $"stored {id.Value.Length} characters";

        var id = SingaporeNationalRegistrationIdentityCard.Parse("S1234567D");
        Assert.Equal("S1234567D", id.Value);
        Assert.Equal("stored 9 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("S1234567D", SingaporeNationalRegistrationIdentityCard.Compact("S1234567D"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["S1234567D", "\u00a71234567D", ""];
        var accepted = inputs.Where(SingaporeNationalRegistrationIdentityCard.IsValid).ToArray();
        Assert.Equal(new[] { "S1234567D" }, accepted);

        var problems = inputs.Select(SingaporeNationalRegistrationIdentityCard.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SingaporeNationalRegistrationIdentityCardException>(() => SingaporeNationalRegistrationIdentityCard.Parse("\u00a71234567D"));
        Assert.Equal(SingaporeNationalRegistrationIdentityCardError.Characters, thrown.Error);
        Assert.False(SingaporeNationalRegistrationIdentityCard.TryParse("\u00a71234567D", out _));
    }
}
