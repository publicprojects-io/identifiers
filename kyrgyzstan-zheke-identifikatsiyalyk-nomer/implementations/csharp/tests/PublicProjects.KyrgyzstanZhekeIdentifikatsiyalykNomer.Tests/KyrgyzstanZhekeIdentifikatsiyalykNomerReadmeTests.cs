// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class KyrgyzstanZhekeIdentifikatsiyalykNomerReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "21501199010012";
        if (KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(KyrgyzstanZhekeIdentifikatsiyalykNomerError error) => error switch
        {
                KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters => "This number contains characters that are not allowed.",
                KyrgyzstanZhekeIdentifikatsiyalykNomerError.Length => "This number has the wrong number of characters.",
                KyrgyzstanZhekeIdentifikatsiyalykNomerError.Checksum => "This number looks mistyped: its check digit does not match.",
                KyrgyzstanZhekeIdentifikatsiyalykNomerError.Date => "The date of birth in this number is not a real date.",
                KyrgyzstanZhekeIdentifikatsiyalykNomerError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate("\u00a71501199010012");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(KyrgyzstanZhekeIdentifikatsiyalykNomer id) => $"stored {id.Value.Length} characters";

        var id = KyrgyzstanZhekeIdentifikatsiyalykNomer.Parse("21501199010012");
        Assert.Equal("21501199010012", id.Value);
        Assert.Equal("stored 14 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("21501199010012", KyrgyzstanZhekeIdentifikatsiyalykNomer.Compact("21501199010012"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["21501199010012", "\u00a71501199010012", ""];
        var accepted = inputs.Where(KyrgyzstanZhekeIdentifikatsiyalykNomer.IsValid).ToArray();
        Assert.Equal(new[] { "21501199010012" }, accepted);

        var problems = inputs.Select(KyrgyzstanZhekeIdentifikatsiyalykNomer.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<KyrgyzstanZhekeIdentifikatsiyalykNomerException>(() => KyrgyzstanZhekeIdentifikatsiyalykNomer.Parse("\u00a71501199010012"));
        Assert.Equal(KyrgyzstanZhekeIdentifikatsiyalykNomerError.Characters, thrown.Error);
        Assert.False(KyrgyzstanZhekeIdentifikatsiyalykNomer.TryParse("\u00a71501199010012", out _));
    }
}
