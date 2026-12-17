// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class TaiwanGuominShenfenzhengTongyiBianhaoReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "A123456789";
        if (TaiwanGuominShenfenzhengTongyiBianhao.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(TaiwanGuominShenfenzhengTongyiBianhao.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(TaiwanGuominShenfenzhengTongyiBianhaoError error) => error switch
        {
                TaiwanGuominShenfenzhengTongyiBianhaoError.Characters => "This number contains characters that are not allowed.",
                TaiwanGuominShenfenzhengTongyiBianhaoError.Length => "This number has the wrong number of characters.",
                TaiwanGuominShenfenzhengTongyiBianhaoError.Checksum => "This number looks mistyped: its check digit does not match.",
                TaiwanGuominShenfenzhengTongyiBianhaoError.Date => "The date of birth in this number is not a real date.",
                TaiwanGuominShenfenzhengTongyiBianhaoError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = TaiwanGuominShenfenzhengTongyiBianhao.Validate("\u00a7123456789");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(TaiwanGuominShenfenzhengTongyiBianhao id) => $"stored {id.Value.Length} characters";

        var id = TaiwanGuominShenfenzhengTongyiBianhao.Parse("A123456789");
        Assert.Equal("A123456789", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("A123456789", TaiwanGuominShenfenzhengTongyiBianhao.Compact("A123456789"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["A123456789", "\u00a7123456789", ""];
        var accepted = inputs.Where(TaiwanGuominShenfenzhengTongyiBianhao.IsValid).ToArray();
        Assert.Equal(new[] { "A123456789" }, accepted);

        var problems = inputs.Select(TaiwanGuominShenfenzhengTongyiBianhao.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<TaiwanGuominShenfenzhengTongyiBianhaoException>(() => TaiwanGuominShenfenzhengTongyiBianhao.Parse("\u00a7123456789"));
        Assert.Equal(TaiwanGuominShenfenzhengTongyiBianhaoError.Characters, thrown.Error);
        Assert.False(TaiwanGuominShenfenzhengTongyiBianhao.TryParse("\u00a7123456789", out _));
    }
}
