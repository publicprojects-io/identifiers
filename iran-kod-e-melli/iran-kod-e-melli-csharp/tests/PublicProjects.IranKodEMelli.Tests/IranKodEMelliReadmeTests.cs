// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class IranKodEMelliReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "0499370899";
        if (IranKodEMelli.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(IranKodEMelli.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(IranKodEMelliError error) => error switch
        {
                IranKodEMelliError.Characters => "This number contains characters that are not allowed.",
                IranKodEMelliError.Length => "This number has the wrong number of characters.",
                IranKodEMelliError.Checksum => "This number looks mistyped: its check digit does not match.",
                IranKodEMelliError.Date => "The date of birth in this number is not a real date.",
                IranKodEMelliError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = IranKodEMelli.Validate("\u00a7499370899");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(IranKodEMelli id) => $"stored {id.Value.Length} characters";

        var id = IranKodEMelli.Parse("0499370899");
        Assert.Equal("0499370899", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("0499370899", IranKodEMelli.Compact("0499370899"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["0499370899", "\u00a7499370899", ""];
        var accepted = inputs.Where(IranKodEMelli.IsValid).ToArray();
        Assert.Equal(new[] { "0499370899" }, accepted);

        var problems = inputs.Select(IranKodEMelli.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<IranKodEMelliException>(() => IranKodEMelli.Parse("\u00a7499370899"));
        Assert.Equal(IranKodEMelliError.Characters, thrown.Error);
        Assert.False(IranKodEMelli.TryParse("\u00a7499370899", out _));
    }
}
