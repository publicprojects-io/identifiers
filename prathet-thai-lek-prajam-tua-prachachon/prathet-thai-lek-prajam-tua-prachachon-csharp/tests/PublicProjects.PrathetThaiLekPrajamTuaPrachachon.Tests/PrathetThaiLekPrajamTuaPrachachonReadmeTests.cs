// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class PrathetThaiLekPrajamTuaPrachachonReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1-1017-00203-51-4";
        if (PrathetThaiLekPrajamTuaPrachachon.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(PrathetThaiLekPrajamTuaPrachachon.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(PrathetThaiLekPrajamTuaPrachachonError error) => error switch
        {
                PrathetThaiLekPrajamTuaPrachachonError.Characters => "This number contains characters that are not allowed.",
                PrathetThaiLekPrajamTuaPrachachonError.Length => "This number has the wrong number of characters.",
                PrathetThaiLekPrajamTuaPrachachonError.Checksum => "This number looks mistyped: its check digit does not match.",
                PrathetThaiLekPrajamTuaPrachachonError.Date => "The date of birth in this number is not a real date.",
                PrathetThaiLekPrajamTuaPrachachonError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = PrathetThaiLekPrajamTuaPrachachon.Validate("\u00a7-1017-00203-51-4");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(PrathetThaiLekPrajamTuaPrachachon id) => $"stored {id.Value.Length} characters";

        var id = PrathetThaiLekPrajamTuaPrachachon.Parse("1-1017-00203-51-4");
        Assert.Equal("1101700203514", id.Value);
        Assert.Equal("stored 13 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1101700203514", PrathetThaiLekPrajamTuaPrachachon.Compact("1-1017-00203-51-4"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1-1017-00203-51-4", "\u00a7-1017-00203-51-4", ""];
        var accepted = inputs.Where(PrathetThaiLekPrajamTuaPrachachon.IsValid).ToArray();
        Assert.Equal(new[] { "1-1017-00203-51-4" }, accepted);

        var problems = inputs.Select(PrathetThaiLekPrajamTuaPrachachon.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<PrathetThaiLekPrajamTuaPrachachonException>(() => PrathetThaiLekPrajamTuaPrachachon.Parse("\u00a7-1017-00203-51-4"));
        Assert.Equal(PrathetThaiLekPrajamTuaPrachachonError.Characters, thrown.Error);
        Assert.False(PrathetThaiLekPrajamTuaPrachachon.TryParse("\u00a7-1017-00203-51-4", out _));
    }
}
