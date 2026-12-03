// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class AustraliaIndividualHealthcareIdentifierReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "8003 6087 6543 2109";
        if (AustraliaIndividualHealthcareIdentifier.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(AustraliaIndividualHealthcareIdentifier.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(AustraliaIndividualHealthcareIdentifierError error) => error switch
        {
                AustraliaIndividualHealthcareIdentifierError.Characters => "This number contains characters that are not allowed.",
                AustraliaIndividualHealthcareIdentifierError.Length => "This number has the wrong number of characters.",
                AustraliaIndividualHealthcareIdentifierError.Checksum => "This number looks mistyped: its check digit does not match.",
                AustraliaIndividualHealthcareIdentifierError.Date => "The date of birth in this number is not a real date.",
                AustraliaIndividualHealthcareIdentifierError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = AustraliaIndividualHealthcareIdentifier.Validate("\u00a7003 6087 6543 2109");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(AustraliaIndividualHealthcareIdentifier id) => $"stored {id.Value.Length} characters";

        var id = AustraliaIndividualHealthcareIdentifier.Parse("8003 6087 6543 2109");
        Assert.Equal("8003608765432109", id.Value);
        Assert.Equal("stored 16 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("8003608765432109", AustraliaIndividualHealthcareIdentifier.Compact("8003 6087 6543 2109"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["8003 6087 6543 2109", "\u00a7003 6087 6543 2109", ""];
        var accepted = inputs.Where(AustraliaIndividualHealthcareIdentifier.IsValid).ToArray();
        Assert.Equal(new[] { "8003 6087 6543 2109" }, accepted);

        var problems = inputs.Select(AustraliaIndividualHealthcareIdentifier.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<AustraliaIndividualHealthcareIdentifierException>(() => AustraliaIndividualHealthcareIdentifier.Parse("\u00a7003 6087 6543 2109"));
        Assert.Equal(AustraliaIndividualHealthcareIdentifierError.Characters, thrown.Error);
        Assert.False(AustraliaIndividualHealthcareIdentifier.TryParse("\u00a7003 6087 6543 2109", out _));
    }
}
