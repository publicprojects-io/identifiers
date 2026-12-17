// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class VietNamCanCuocCongDanReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "001 0 80 123456";
        if (VietNamCanCuocCongDan.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(VietNamCanCuocCongDan.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(VietNamCanCuocCongDanError error) => error switch
        {
                VietNamCanCuocCongDanError.Characters => "This number contains characters that are not allowed.",
                VietNamCanCuocCongDanError.Length => "This number has the wrong number of characters.",
                VietNamCanCuocCongDanError.Checksum => "This number looks mistyped: its check digit does not match.",
                VietNamCanCuocCongDanError.Date => "The date of birth in this number is not a real date.",
                VietNamCanCuocCongDanError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = VietNamCanCuocCongDan.Validate("\u00a701 0 80 123456");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(VietNamCanCuocCongDan id) => $"stored {id.Value.Length} characters";

        var id = VietNamCanCuocCongDan.Parse("001 0 80 123456");
        Assert.Equal("001080123456", id.Value);
        Assert.Equal("stored 12 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("001080123456", VietNamCanCuocCongDan.Compact("001 0 80 123456"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["001 0 80 123456", "\u00a701 0 80 123456", ""];
        var accepted = inputs.Where(VietNamCanCuocCongDan.IsValid).ToArray();
        Assert.Equal(new[] { "001 0 80 123456" }, accepted);

        var problems = inputs.Select(VietNamCanCuocCongDan.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<VietNamCanCuocCongDanException>(() => VietNamCanCuocCongDan.Parse("\u00a701 0 80 123456"));
        Assert.Equal(VietNamCanCuocCongDanError.Characters, thrown.Error);
        Assert.False(VietNamCanCuocCongDan.TryParse("\u00a701 0 80 123456", out _));
    }
}
