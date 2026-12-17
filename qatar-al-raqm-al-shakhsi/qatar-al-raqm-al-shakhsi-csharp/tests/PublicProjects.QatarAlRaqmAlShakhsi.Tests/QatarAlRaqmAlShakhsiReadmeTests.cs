// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class QatarAlRaqmAlShakhsiReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "28563412345";
        if (QatarAlRaqmAlShakhsi.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(QatarAlRaqmAlShakhsi.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(QatarAlRaqmAlShakhsiError error) => error switch
        {
                QatarAlRaqmAlShakhsiError.Characters => "This number contains characters that are not allowed.",
                QatarAlRaqmAlShakhsiError.Length => "This number has the wrong number of characters.",
                QatarAlRaqmAlShakhsiError.Checksum => "This number looks mistyped: its check digit does not match.",
                QatarAlRaqmAlShakhsiError.Date => "The date of birth in this number is not a real date.",
                QatarAlRaqmAlShakhsiError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = QatarAlRaqmAlShakhsi.Validate("\u00a78563412345");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(QatarAlRaqmAlShakhsi id) => $"stored {id.Value.Length} characters";

        var id = QatarAlRaqmAlShakhsi.Parse("28563412345");
        Assert.Equal("28563412345", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("28563412345", QatarAlRaqmAlShakhsi.Compact("28563412345"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["28563412345", "\u00a78563412345", ""];
        var accepted = inputs.Where(QatarAlRaqmAlShakhsi.IsValid).ToArray();
        Assert.Equal(new[] { "28563412345" }, accepted);

        var problems = inputs.Select(QatarAlRaqmAlShakhsi.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<QatarAlRaqmAlShakhsiException>(() => QatarAlRaqmAlShakhsi.Parse("\u00a78563412345"));
        Assert.Equal(QatarAlRaqmAlShakhsiError.Characters, thrown.Error);
        Assert.False(QatarAlRaqmAlShakhsi.TryParse("\u00a78563412345", out _));
    }
}
