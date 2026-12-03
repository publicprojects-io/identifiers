// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class BelgiqueNumeroDeRegistreNationalReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "85.07.30-033.28";
        if (BelgiqueNumeroDeRegistreNational.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(BelgiqueNumeroDeRegistreNational.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(BelgiqueNumeroDeRegistreNationalError error) => error switch
        {
                BelgiqueNumeroDeRegistreNationalError.Characters => "This number contains characters that are not allowed.",
                BelgiqueNumeroDeRegistreNationalError.Length => "This number has the wrong number of characters.",
                BelgiqueNumeroDeRegistreNationalError.Checksum => "This number looks mistyped: its check digit does not match.",
                BelgiqueNumeroDeRegistreNationalError.Date => "The date of birth in this number is not a real date.",
                BelgiqueNumeroDeRegistreNationalError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = BelgiqueNumeroDeRegistreNational.Validate("\u00a75.07.30-033.28");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(BelgiqueNumeroDeRegistreNational id) => $"stored {id.Value.Length} characters";

        var id = BelgiqueNumeroDeRegistreNational.Parse("85.07.30-033.28");
        Assert.Equal("85073003328", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("85073003328", BelgiqueNumeroDeRegistreNational.Compact("85.07.30-033.28"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["85.07.30-033.28", "\u00a75.07.30-033.28", ""];
        var accepted = inputs.Where(BelgiqueNumeroDeRegistreNational.IsValid).ToArray();
        Assert.Equal(new[] { "85.07.30-033.28" }, accepted);

        var problems = inputs.Select(BelgiqueNumeroDeRegistreNational.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<BelgiqueNumeroDeRegistreNationalException>(() => BelgiqueNumeroDeRegistreNational.Parse("\u00a75.07.30-033.28"));
        Assert.Equal(BelgiqueNumeroDeRegistreNationalError.Characters, thrown.Error);
        Assert.False(BelgiqueNumeroDeRegistreNational.TryParse("\u00a75.07.30-033.28", out _));
    }
}
