// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class QazaqstanZhekeSaikestendiruNomiriReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "950101300016";
        if (QazaqstanZhekeSaikestendiruNomiri.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(QazaqstanZhekeSaikestendiruNomiri.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(QazaqstanZhekeSaikestendiruNomiriError error) => error switch
        {
                QazaqstanZhekeSaikestendiruNomiriError.Characters => "This number contains characters that are not allowed.",
                QazaqstanZhekeSaikestendiruNomiriError.Length => "This number has the wrong number of characters.",
                QazaqstanZhekeSaikestendiruNomiriError.Checksum => "This number looks mistyped: its check digit does not match.",
                QazaqstanZhekeSaikestendiruNomiriError.Date => "The date of birth in this number is not a real date.",
                QazaqstanZhekeSaikestendiruNomiriError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = QazaqstanZhekeSaikestendiruNomiri.Validate("\u00a750101300016");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(QazaqstanZhekeSaikestendiruNomiri id) => $"stored {id.Value.Length} characters";

        var id = QazaqstanZhekeSaikestendiruNomiri.Parse("950101300016");
        Assert.Equal("950101300016", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("950101300016", QazaqstanZhekeSaikestendiruNomiri.Compact("950101300016"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["950101300016", "\u00a750101300016", ""];
        var accepted = inputs.Where(QazaqstanZhekeSaikestendiruNomiri.IsValid).ToArray();
        Assert.Equal(new[] { "950101300016" }, accepted);

        var problems = inputs.Select(QazaqstanZhekeSaikestendiruNomiri.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<QazaqstanZhekeSaikestendiruNomiriException>(() => QazaqstanZhekeSaikestendiruNomiri.Parse("\u00a750101300016"));
        Assert.Equal(QazaqstanZhekeSaikestendiruNomiriError.Characters, thrown.Error);
        Assert.False(QazaqstanZhekeSaikestendiruNomiri.TryParse("\u00a750101300016", out _));
    }
}
