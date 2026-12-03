// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class SchweizAhvNummerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "756.9217.0769.85";
        if (SchweizAhvNummer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(SchweizAhvNummer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(SchweizAhvNummerError error) => error switch
        {
                SchweizAhvNummerError.Characters => "This number contains characters that are not allowed.",
                SchweizAhvNummerError.Length => "This number has the wrong number of characters.",
                SchweizAhvNummerError.Checksum => "This number looks mistyped: its check digit does not match.",
                SchweizAhvNummerError.Date => "The date of birth in this number is not a real date.",
                SchweizAhvNummerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = SchweizAhvNummer.Validate("\u00a756.9217.0769.85");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(SchweizAhvNummer id) => $"stored {id.Value.Length} characters";

        var id = SchweizAhvNummer.Parse("756.9217.0769.85");
        Assert.Equal("7569217076985", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("7569217076985", SchweizAhvNummer.Compact("756.9217.0769.85"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["756.9217.0769.85", "\u00a756.9217.0769.85", ""];
        var accepted = inputs.Where(SchweizAhvNummer.IsValid).ToArray();
        Assert.Equal(new[] { "756.9217.0769.85" }, accepted);

        var problems = inputs.Select(SchweizAhvNummer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<SchweizAhvNummerException>(() => SchweizAhvNummer.Parse("\u00a756.9217.0769.85"));
        Assert.Equal(SchweizAhvNummerError.Characters, thrown.Error);
        Assert.False(SchweizAhvNummer.TryParse("\u00a756.9217.0769.85", out _));
    }
}
