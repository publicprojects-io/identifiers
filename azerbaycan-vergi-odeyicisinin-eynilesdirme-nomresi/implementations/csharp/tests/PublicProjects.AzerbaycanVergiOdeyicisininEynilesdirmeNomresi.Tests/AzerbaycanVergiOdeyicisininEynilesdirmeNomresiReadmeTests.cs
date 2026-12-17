// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class AzerbaycanVergiOdeyicisininEynilesdirmeNomresiReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "1400057421";
        if (AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError error) => error switch
        {
                AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters => "This number contains characters that are not allowed.",
                AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Length => "This number has the wrong number of characters.",
                AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Checksum => "This number looks mistyped: its check digit does not match.",
                AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Date => "The date of birth in this number is not a real date.",
                AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate("\u00a7400057421");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi id) => $"stored {id.Value.Length} characters";

        var id = AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Parse("1400057421");
        Assert.Equal("1400057421", id.Value);
        Assert.Equal("stored 10 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("1400057421", AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Compact("1400057421"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["1400057421", "\u00a7400057421", ""];
        var accepted = inputs.Where(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.IsValid).ToArray();
        Assert.Equal(new[] { "1400057421" }, accepted);

        var problems = inputs.Select(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<AzerbaycanVergiOdeyicisininEynilesdirmeNomresiException>(() => AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.Parse("\u00a7400057421"));
        Assert.Equal(AzerbaycanVergiOdeyicisininEynilesdirmeNomresiError.Characters, thrown.Error);
        Assert.False(AzerbaycanVergiOdeyicisininEynilesdirmeNomresi.TryParse("\u00a7400057421", out _));
    }
}
