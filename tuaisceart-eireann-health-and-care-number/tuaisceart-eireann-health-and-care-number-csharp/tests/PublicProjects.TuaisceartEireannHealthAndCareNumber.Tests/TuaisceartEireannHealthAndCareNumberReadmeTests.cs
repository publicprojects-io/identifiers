// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class TuaisceartEireannHealthAndCareNumberReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "943 476 5919";
        if (TuaisceartEireannHealthAndCareNumber.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(TuaisceartEireannHealthAndCareNumber.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(TuaisceartEireannHealthAndCareNumberError error) => error switch
        {
                TuaisceartEireannHealthAndCareNumberError.Characters => "This number contains characters that are not allowed.",
                TuaisceartEireannHealthAndCareNumberError.Length => "This number has the wrong number of characters.",
                TuaisceartEireannHealthAndCareNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
                TuaisceartEireannHealthAndCareNumberError.Date => "The date of birth in this number is not a real date.",
                TuaisceartEireannHealthAndCareNumberError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = TuaisceartEireannHealthAndCareNumber.Validate("\u00a743 476 5919");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(TuaisceartEireannHealthAndCareNumber id) => $"stored {id.Value.Length} characters";

        var id = TuaisceartEireannHealthAndCareNumber.Parse("943 476 5919");
        Assert.Equal("9434765919", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("9434765919", TuaisceartEireannHealthAndCareNumber.Compact("943 476 5919"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["943 476 5919", "\u00a743 476 5919", ""];
        var accepted = inputs.Where(TuaisceartEireannHealthAndCareNumber.IsValid).ToArray();
        Assert.Equal(new[] { "943 476 5919" }, accepted);

        var problems = inputs.Select(TuaisceartEireannHealthAndCareNumber.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<TuaisceartEireannHealthAndCareNumberException>(() => TuaisceartEireannHealthAndCareNumber.Parse("\u00a743 476 5919"));
        Assert.Equal(TuaisceartEireannHealthAndCareNumberError.Characters, thrown.Error);
        Assert.False(TuaisceartEireannHealthAndCareNumber.TryParse("\u00a743 476 5919", out _));
    }
}
