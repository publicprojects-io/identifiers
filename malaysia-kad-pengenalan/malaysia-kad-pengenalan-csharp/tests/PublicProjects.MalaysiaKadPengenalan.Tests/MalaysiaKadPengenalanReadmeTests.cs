// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class MalaysiaKadPengenalanReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "800101-14-5678";
        if (MalaysiaKadPengenalan.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(MalaysiaKadPengenalan.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(MalaysiaKadPengenalanError error) => error switch
        {
                MalaysiaKadPengenalanError.Characters => "This number contains characters that are not allowed.",
                MalaysiaKadPengenalanError.Length => "This number has the wrong number of characters.",
                MalaysiaKadPengenalanError.Checksum => "This number looks mistyped: its check digit does not match.",
                MalaysiaKadPengenalanError.Date => "The date of birth in this number is not a real date.",
                MalaysiaKadPengenalanError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = MalaysiaKadPengenalan.Validate("\u00a700101-14-5678");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(MalaysiaKadPengenalan id) => $"stored {id.Value.Length} characters";

        var id = MalaysiaKadPengenalan.Parse("800101-14-5678");
        Assert.Equal("800101145678", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("800101145678", MalaysiaKadPengenalan.Compact("800101-14-5678"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["800101-14-5678", "\u00a700101-14-5678", ""];
        var accepted = inputs.Where(MalaysiaKadPengenalan.IsValid).ToArray();
        Assert.Equal(new[] { "800101-14-5678" }, accepted);

        var problems = inputs.Select(MalaysiaKadPengenalan.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<MalaysiaKadPengenalanException>(() => MalaysiaKadPengenalan.Parse("\u00a700101-14-5678"));
        Assert.Equal(MalaysiaKadPengenalanError.Characters, thrown.Error);
        Assert.False(MalaysiaKadPengenalan.TryParse("\u00a700101-14-5678", out _));
    }
}
