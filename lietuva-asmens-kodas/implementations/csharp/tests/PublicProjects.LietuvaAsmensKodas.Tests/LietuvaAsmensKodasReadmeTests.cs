// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class LietuvaAsmensKodasReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "33309240064";
        if (LietuvaAsmensKodas.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(LietuvaAsmensKodas.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(LietuvaAsmensKodasError error) => error switch
        {
                LietuvaAsmensKodasError.Characters => "This number contains characters that are not allowed.",
                LietuvaAsmensKodasError.Length => "This number has the wrong number of characters.",
                LietuvaAsmensKodasError.Checksum => "This number looks mistyped: its check digit does not match.",
                LietuvaAsmensKodasError.Date => "The date of birth in this number is not a real date.",
                LietuvaAsmensKodasError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = LietuvaAsmensKodas.Validate("\u00a73309240064");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(LietuvaAsmensKodas id) => $"stored {id.Value.Length} characters";

        var id = LietuvaAsmensKodas.Parse("33309240064");
        Assert.Equal("33309240064", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("33309240064", LietuvaAsmensKodas.Compact("33309240064"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["33309240064", "\u00a73309240064", ""];
        var accepted = inputs.Where(LietuvaAsmensKodas.IsValid).ToArray();
        Assert.Equal(new[] { "33309240064" }, accepted);

        var problems = inputs.Select(LietuvaAsmensKodas.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<LietuvaAsmensKodasException>(() => LietuvaAsmensKodas.Parse("\u00a73309240064"));
        Assert.Equal(LietuvaAsmensKodasError.Characters, thrown.Error);
        Assert.False(LietuvaAsmensKodas.TryParse("\u00a73309240064", out _));
    }
}
