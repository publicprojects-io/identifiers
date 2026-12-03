// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class BharatAadhaarReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "2341 2341 2346";
        if (BharatAadhaar.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(BharatAadhaar.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(BharatAadhaarError error) => error switch
        {
                BharatAadhaarError.Characters => "This number contains characters that are not allowed.",
                BharatAadhaarError.Length => "This number has the wrong number of characters.",
                BharatAadhaarError.Checksum => "This number looks mistyped: its check digit does not match.",
                BharatAadhaarError.Date => "The date of birth in this number is not a real date.",
                BharatAadhaarError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = BharatAadhaar.Validate("\u00a7341 2341 2346");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(BharatAadhaar id) => $"stored {id.Value.Length} characters";

        var id = BharatAadhaar.Parse("2341 2341 2346");
        Assert.Equal("234123412346", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("234123412346", BharatAadhaar.Compact("2341 2341 2346"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["2341 2341 2346", "\u00a7341 2341 2346", ""];
        var accepted = inputs.Where(BharatAadhaar.IsValid).ToArray();
        Assert.Equal(new[] { "2341 2341 2346" }, accepted);

        var problems = inputs.Select(BharatAadhaar.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<BharatAadhaarException>(() => BharatAadhaar.Parse("\u00a7341 2341 2346"));
        Assert.Equal(BharatAadhaarError.Characters, thrown.Error);
        Assert.False(BharatAadhaar.TryParse("\u00a7341 2341 2346", out _));
    }
}
