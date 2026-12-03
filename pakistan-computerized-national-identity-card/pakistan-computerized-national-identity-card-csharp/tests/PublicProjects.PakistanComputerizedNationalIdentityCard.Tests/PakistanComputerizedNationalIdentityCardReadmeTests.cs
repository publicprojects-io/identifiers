// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PakistanComputerizedNationalIdentityCardReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "35202-1234567-1";
        if (PakistanComputerizedNationalIdentityCard.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PakistanComputerizedNationalIdentityCard.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PakistanComputerizedNationalIdentityCardError error) => error switch
        {
                PakistanComputerizedNationalIdentityCardError.Characters => "This number contains characters that are not allowed.",
                PakistanComputerizedNationalIdentityCardError.Length => "This number has the wrong number of characters.",
                PakistanComputerizedNationalIdentityCardError.Checksum => "This number looks mistyped: its check digit does not match.",
                PakistanComputerizedNationalIdentityCardError.Date => "The date of birth in this number is not a real date.",
                PakistanComputerizedNationalIdentityCardError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PakistanComputerizedNationalIdentityCard.Validate("\u00a75202-1234567-1");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PakistanComputerizedNationalIdentityCard id) => $"stored {id.Value.Length} characters";

        var id = PakistanComputerizedNationalIdentityCard.Parse("35202-1234567-1");
        Assert.Equal("3520212345671", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("3520212345671", PakistanComputerizedNationalIdentityCard.Compact("35202-1234567-1"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["35202-1234567-1", "\u00a75202-1234567-1", ""];
        var accepted = inputs.Where(PakistanComputerizedNationalIdentityCard.IsValid).ToArray();
        Assert.Equal(new[] { "35202-1234567-1" }, accepted);

        var problems = inputs.Select(PakistanComputerizedNationalIdentityCard.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PakistanComputerizedNationalIdentityCardException>(() => PakistanComputerizedNationalIdentityCard.Parse("\u00a75202-1234567-1"));
        Assert.Equal(PakistanComputerizedNationalIdentityCardError.Characters, thrown.Error);
        Assert.False(PakistanComputerizedNationalIdentityCard.TryParse("\u00a75202-1234567-1", out _));
    }
}
